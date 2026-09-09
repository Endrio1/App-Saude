import { HealthUnitType } from '@prisma/client';
import prisma from '../config/database';

export interface NearbyFilterOptions {
  latitude: number;
  longitude: number;
  radiusKm?: number;
  type?: HealthUnitType;
  serviceId?: string;
  vaccineId?: string;
  search?: string;
  limit?: number;
}

export interface UnitWithDistance {
  id: string;
  name: string;
  tradeName: string | null;
  type: HealthUnitType;
  address: string;
  number: string | null;
  neighborhood: string;
  city: string;
  state: string;
  zipCode: string | null;
  phone: string | null;
  emergencyPhone: string | null;
  openingHours: string;
  is24Hours: boolean;
  latitude: number;
  longitude: number;
  distanceKm: number;
  servicesCount?: number;
  vaccinesCount?: number;
}

export class HealthUnitService {
  /**
   * Busca unidades de saúde próximas com cálculo de distância geoespacial (PostGIS)
   */
  async findNearby(options: NearbyFilterOptions): Promise<UnitWithDistance[]> {
    const {
      latitude,
      longitude,
      radiusKm = 30,
      type,
      serviceId,
      vaccineId,
      search,
      limit = 50,
    } = options;

    // Constrói condições WHERE dinâmicas com segurança parametrizada
    const conditions: string[] = ['u."isActive" = true'];
    const params: (string | number)[] = [longitude, latitude, radiusKm * 1000]; // $1, $2, $3

    let paramIdx = 4;

    if (type) {
      conditions.push(`u."type"::text = $${paramIdx}`);
      params.push(type);
      paramIdx++;
    }

    if (serviceId) {
      conditions.push(`EXISTS (
        SELECT 1 FROM health_unit_services hus
        WHERE hus."healthUnitId" = u.id AND hus."serviceId" = $${paramIdx} AND hus."isAvailable" = true
      )`);
      params.push(serviceId);
      paramIdx++;
    }

    if (vaccineId) {
      conditions.push(`EXISTS (
        SELECT 1 FROM health_unit_vaccines huv
        WHERE huv."healthUnitId" = u.id AND huv."vaccineId" = $${paramIdx} AND huv."inStock" = true
      )`);
      params.push(vaccineId);
      paramIdx++;
    }

    if (search && search.trim().length > 0) {
      conditions.push(`(
        u."name" ILIKE $${paramIdx} OR
        u."tradeName" ILIKE $${paramIdx} OR
        u."neighborhood" ILIKE $${paramIdx} OR
        u."city" ILIKE $${paramIdx}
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
        u.name,
        u."tradeName",
        u.type,
        u.address,
        u.number,
        u.neighborhood,
        u.city,
        u.state,
        u."zipCode",
        u.phone,
        u."emergencyPhone",
        u."openingHours",
        u."is24Hours",
        u.latitude,
        u.longitude,
        ROUND((ST_DistanceSphere(ST_MakePoint(u.longitude, u.latitude), ST_MakePoint($1, $2)) / 1000.0)::numeric, 2) AS "distanceKm"
      FROM health_units u
      ${whereClause}
      AND ST_DistanceSphere(ST_MakePoint(u.longitude, u.latitude), ST_MakePoint($1, $2)) <= $3
      ORDER BY "distanceKm" ASC
      LIMIT $${limitParamIdx};
    `;

    try {
      const results = await prisma.$queryRawUnsafe<UnitWithDistance[]>(rawQuery, ...params);
      return results.map((unit) => ({
        ...unit,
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
    const { latitude, longitude, radiusKm = 30, type, search, limit = 50 } = options;

    const units = await prisma.healthUnit.findMany({
      where: {
        isActive: true,
        ...(type ? { type } : {}),
        ...(search
          ? {
              OR: [
                { name: { contains: search, mode: 'insensitive' } },
                { tradeName: { contains: search, mode: 'insensitive' } },
                { neighborhood: { contains: search, mode: 'insensitive' } },
                { city: { contains: search, mode: 'insensitive' } },
              ],
            }
          : {}),
      },
    });

    const withDistances = units
      .map((u) => {
        const dist = this.calculateHaversineDistance(latitude, longitude, u.latitude, u.longitude);
        return {
          id: u.id,
          name: u.name,
          tradeName: u.tradeName,
          type: u.type,
          address: u.address,
          number: u.number,
          neighborhood: u.neighborhood,
          city: u.city,
          state: u.state,
          zipCode: u.zipCode,
          phone: u.phone,
          emergencyPhone: u.emergencyPhone,
          openingHours: u.openingHours,
          is24Hours: u.is24Hours,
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
  async getUnitById(id: string) {
    const unit = await prisma.healthUnit.findUnique({
      where: { id },
      include: {
        services: {
          where: { isAvailable: true },
          include: {
            service: true,
          },
        },
        vaccines: {
          include: {
            vaccine: true,
          },
        },
      },
    });

    if (!unit) return null;

    return {
      id: unit.id,
      name: unit.name,
      tradeName: unit.tradeName,
      type: unit.type,
      address: unit.address,
      number: unit.number,
      neighborhood: unit.neighborhood,
      city: unit.city,
      state: unit.state,
      zipCode: unit.zipCode,
      phone: unit.phone,
      emergencyPhone: unit.emergencyPhone,
      openingHours: unit.openingHours,
      is24Hours: unit.is24Hours,
      latitude: unit.latitude,
      longitude: unit.longitude,
      services: unit.services.map((hus) => ({
        id: hus.service.id,
        name: hus.service.name,
        category: hus.service.category,
        description: hus.service.description,
        notes: hus.notes,
      })),
      vaccines: unit.vaccines.map((huv) => ({
        id: huv.vaccine.id,
        name: huv.vaccine.name,
        targetGroup: huv.vaccine.targetGroup,
        description: huv.vaccine.description,
        inStock: huv.inStock,
      })),
    };
  }
}

export const healthUnitService = new HealthUnitService();
