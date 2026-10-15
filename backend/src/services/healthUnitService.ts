import prisma from '../config/database';

export interface NearbyFilterOptions {
  latitude: number;
  longitude: number;
  radiusKm?: number;
  tipo?: string;
  serviceId?: string;
  vaccineId?: string;
  search?: string;
  limit?: number;
}

export interface UnitWithDistance {
  id: number;
  cnes: string | null;
  nome: string;
  tipo: string | null;
  endereco: string | null;
  bairro: string | null;
  cep: string | null;
  telefone: string | null;
  horarioFuncionamento: string | null;
  is24h: boolean;
  latitude: number | null;
  longitude: number | null;
  distanceKm: number;
}

export class HealthUnitService {
  /** Retorna o catálogo completo para sincronização e uso offline no aplicativo. */
  async getCatalog() {
    const units = await prisma.unidadeSaude.findMany({
      orderBy: [{ bairro: 'asc' }, { nome: 'asc' }],
      include: {
        services: { where: { isAvailable: true }, include: { servico: true } },
        vaccines: { include: { vacina: true } },
      },
    });

    // The mobile client is scoped to Santarém. Require the municipality in the
    // stored address so old cross-city demo fixtures cannot become map pins.
    return units.filter((unit) => /santar[eé]m/i.test(unit.endereco ?? '')).map((unit) => ({
      id: Number(unit.id), cnes: unit.cnes, nome: unit.nome, tipo: unit.tipo,
      endereco: unit.endereco, bairro: unit.bairro, cep: unit.cep,
      telefone: unit.telefone, horarioFuncionamento: unit.horarioFuncionamento,
      is24h: unit.is24h, latitude: unit.latitude, longitude: unit.longitude,
      services: unit.services.map((item) => ({
        id: item.servico.id, name: item.servico.name, category: item.servico.category,
        description: item.servico.description, notes: item.notes,
      })),
      vaccines: unit.vaccines.map((item) => ({
        id: item.vacina.id, name: item.vacina.name, targetGroup: item.vacina.targetGroup,
        description: item.vacina.description, inStock: item.inStock,
      })),
    }));
  }

  /**
   * Busca unidades de saúde próximas com cálculo de distância geoespacial (PostGIS)
   */
  async findNearby(options: NearbyFilterOptions): Promise<UnitWithDistance[]> {
    const {
      latitude,
      longitude,
      radiusKm = 30,
      tipo,
      serviceId,
      vaccineId,
      search,
      limit = 50,
    } = options;

    // Constrói condições WHERE dinâmicas com segurança parametrizada
    const conditions: string[] = [
      'u.latitude IS NOT NULL',
      'u.longitude IS NOT NULL',
      "(u.endereco ILIKE '%Santarém%' OR u.endereco ILIKE '%Santarem%')",
    ];
    const params: (string | number)[] = [longitude, latitude, radiusKm * 1000]; // $1, $2, $3

    let paramIdx = 4;

    if (tipo && tipo.toUpperCase() !== 'TODAS') {
      const tUpper = tipo.trim().toUpperCase();
      if (tUpper === 'UBS') {
        conditions.push(`(u.tipo ILIKE 'ubs' OR u.tipo ILIKE 'usf' OR u.tipo ILIKE 'centro_de_saude' OR u.tipo ILIKE 'posto_de_saude')`);
      } else if (tUpper === 'UPA') {
        conditions.push(`(u.tipo ILIKE 'upa' OR u.tipo ILIKE '%pronto%' OR u.is_24h = true)`);
      } else if (tUpper === 'HOSPITAL') {
        conditions.push(`(u.tipo ILIKE 'hospital' OR u.tipo ILIKE '%hospital%')`);
      } else {
        conditions.push(`u.tipo ILIKE $${paramIdx}`);
        params.push(tipo.trim());
        paramIdx++;
      }
    }

    if (serviceId) {
      conditions.push(`EXISTS (
        SELECT 1 FROM unidade_saude_servicos uss
        WHERE uss.unidade_id = u.id AND uss.servico_id = $${paramIdx} AND uss.is_available = true
      )`);
      params.push(serviceId);
      paramIdx++;
    }

    if (vaccineId) {
      conditions.push(`EXISTS (
        SELECT 1 FROM unidade_saude_vacinas usv
        WHERE usv.unidade_id = u.id AND usv.vacina_id = $${paramIdx} AND usv.in_stock = true
      )`);
      params.push(vaccineId);
      paramIdx++;
    }

    if (search && search.trim().length > 0) {
      conditions.push(`(
        u.nome ILIKE $${paramIdx} OR
        u.bairro ILIKE $${paramIdx} OR
        u.endereco ILIKE $${paramIdx}
      )`);
      params.push(`%${search.trim()}%`);
      paramIdx++;
    }

    params.push(limit);
    const limitParamIdx = paramIdx;

    const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    // Utiliza PostGIS ST_DistanceSphere para cálculo preciso em metros e converte para km
    // ST_MakePoint(lon, lat) requer longitude primeiro e latitude em segundo
    const rawQuery = `
      SELECT 
        u.id,
        u.cnes,
        u.nome,
        u.tipo,
        u.endereco,
        u.bairro,
        u.cep,
        u.telefone,
        u.horario_funcionamento AS "horarioFuncionamento",
        u.is_24h AS "is24h",
        u.latitude,
        u.longitude,
        ROUND((ST_DistanceSphere(ST_MakePoint(u.longitude, u.latitude), ST_MakePoint($1, $2)) / 1000.0)::numeric, 2) AS "distanceKm"
      FROM unidades_saude u
      ${whereClause}
      AND ST_DistanceSphere(ST_MakePoint(u.longitude, u.latitude), ST_MakePoint($1, $2)) <= $3
      ORDER BY "distanceKm" ASC
      LIMIT $${limitParamIdx};
    `;

    try {
      const results = await prisma.$queryRawUnsafe<UnitWithDistance[]>(rawQuery, ...params);
      return results.map((unit) => ({
        ...unit,
        id: Number(unit.id),
        distanceKm: Number(unit.distanceKm),
      }));
    } catch (error) {
      // Fallback gracioso com fórmula de Haversine se a extensão PostGIS não estiver ativa
      console.warn('PostGIS ST_DistanceSphere falhou, utilizando fallback Haversine:', error);
      return this.fallbackHaversineQuery(options);
    }
  }

  /**
   * Fallback matemático Haversine caso a extensão PostGIS não esteja instalada no ambiente de testes
   */
  private async fallbackHaversineQuery(options: NearbyFilterOptions): Promise<UnitWithDistance[]> {
    const { latitude, longitude, radiusKm = 30, tipo, search, limit = 50 } = options;

    let tipoCondition: any = undefined;
    if (tipo && tipo.toUpperCase() !== 'TODAS') {
      const tUpper = tipo.trim().toUpperCase();
      if (tUpper === 'UBS') {
        tipoCondition = {
          in: ['ubs', 'usf', 'centro_de_saude', 'posto_de_saude', 'UBS', 'USF'],
        };
      } else if (tUpper === 'UPA') {
        tipoCondition = {
          in: ['upa', 'UPA'],
        };
      } else if (tUpper === 'HOSPITAL') {
        tipoCondition = {
          in: ['hospital', 'HOSPITAL'],
        };
      } else {
        tipoCondition = {
          equals: tipo.trim(),
          mode: 'insensitive' as const,
        };
      }
    }

    const units = await prisma.unidadeSaude.findMany({
      where: {
        latitude: { not: null },
        longitude: { not: null },
        ...(tipoCondition ? { tipo: tipoCondition } : {}),
        ...(search
          ? {
              OR: [
                { nome: { contains: search, mode: 'insensitive' as const } },
                { bairro: { contains: search, mode: 'insensitive' as const } },
                { endereco: { contains: search, mode: 'insensitive' as const } },
              ],
            }
          : {}),
      },
    });

    const withDistances = units
      .map((u) => {
        const dist = this.calculateHaversineDistance(latitude, longitude, u.latitude!, u.longitude!);
        return {
          id: Number(u.id),
          cnes: u.cnes,
          nome: u.nome,
          tipo: u.tipo,
          endereco: u.endereco,
          bairro: u.bairro,
          cep: u.cep,
          telefone: u.telefone,
          horarioFuncionamento: u.horarioFuncionamento,
          is24h: u.is24h,
          latitude: u.latitude,
          longitude: u.longitude,
          distanceKm: Number(dist.toFixed(2)),
        };
      })
      .filter((u) => u.distanceKm <= radiusKm)
      .sort((a, b) => a.distanceKm - b.distanceKm)
      .slice(0, limit);

    return withDistances;
  }

  private calculateHaversineDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // Raio da Terra em km
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos((lat1 * Math.PI) / 180) *
        Math.cos((lat2 * Math.PI) / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  /**
   * Obtém detalhes completos de uma unidade específica incluindo seus serviços e vacinas
   */
  async getUnitById(id: bigint) {
    const unit = await prisma.unidadeSaude.findFirst({
      where: {
        id,
        OR: [
          { endereco: { contains: 'Santarém', mode: 'insensitive' } },
          { endereco: { contains: 'Santarem', mode: 'insensitive' } },
        ],
      },
      include: {
        services: {
          where: { isAvailable: true },
          include: {
            servico: true,
          },
        },
        vaccines: {
          include: {
            vacina: true,
          },
        },
      },
    });

    if (!unit) return null;

    return {
      id: Number(unit.id),
      cnes: unit.cnes,
      nome: unit.nome,
      tipo: unit.tipo,
      endereco: unit.endereco,
      bairro: unit.bairro,
      cep: unit.cep,
      telefone: unit.telefone,
      horarioFuncionamento: unit.horarioFuncionamento,
      is24h: unit.is24h,
      latitude: unit.latitude,
      longitude: unit.longitude,
      services: unit.services.map((uss) => ({
        id: uss.servico.id,
        name: uss.servico.name,
        category: uss.servico.category,
        description: uss.servico.description,
        notes: uss.notes,
      })),
      vaccines: unit.vaccines.map((usv) => ({
        id: usv.vacina.id,
        name: usv.vacina.name,
        targetGroup: usv.vacina.targetGroup,
        description: usv.vacina.description,
        inStock: usv.inStock,
      })),
    };
  }
}

export const healthUnitService = new HealthUnitService();
