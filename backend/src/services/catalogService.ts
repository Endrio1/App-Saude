import prisma from '../config/database';

export class CatalogService {
  /**
   * Retorna todas as vacinas cadastradas e quantas unidades a possuem em estoque
   */
  async getVaccines() {
    const vaccines = await prisma.vacina.findMany({
      orderBy: { name: 'asc' },
      include: {
        unidades: { where: { inStock: true }, include: { unidade: true } },
      },
    });

    return vaccines.map((v) => ({
      id: v.id,
      name: v.name,
      targetGroup: v.targetGroup,
      description: v.description,
      availableUnitsCount: v.unidades.filter((link) => /santar[eé]m/i.test(link.unidade.endereco ?? '')).length,
    }));
  }

  /**
   * Retorna todas as unidades que possuem uma vacina específica em estoque
   */
  async getUnitsByVaccine(vaccineId: string) {
    const vaccine = await prisma.vacina.findUnique({
      where: { id: vaccineId },
      include: {
        unidades: {
          where: { inStock: true },
          include: {
            unidade: true,
          },
        },
      },
    });

    if (!vaccine) return null;

    return {
      vaccine: {
        id: vaccine.id,
        name: vaccine.name,
        targetGroup: vaccine.targetGroup,
        description: vaccine.description,
      },
      units: vaccine.unidades.filter((usv) => /santar[eé]m/i.test(usv.unidade.endereco ?? '')).map((usv) => ({
        id: Number(usv.unidade.id),
        cnes: usv.unidade.cnes,
        nome: usv.unidade.nome,
        tipo: usv.unidade.tipo,
        endereco: usv.unidade.endereco,
        bairro: usv.unidade.bairro,
        cep: usv.unidade.cep,
        telefone: usv.unidade.telefone,
        horarioFuncionamento: usv.unidade.horarioFuncionamento,
        is24h: usv.unidade.is24h,
        latitude: usv.unidade.latitude,
        longitude: usv.unidade.longitude,
      })),
    };
  }

  /**
   * Retorna todos os serviços de saúde categorizados
   */
  async getServices() {
    const services = await prisma.servico.findMany({
      orderBy: [{ category: 'asc' }, { name: 'asc' }],
      include: {
        unidades: { where: { isAvailable: true }, include: { unidade: true } },
      },
    });

    return services.map((s) => ({
      id: s.id,
      name: s.name,
      category: s.category,
      description: s.description,
      availableUnitsCount: s.unidades.filter((link) => /santar[eé]m/i.test(link.unidade.endereco ?? '')).length,
    }));
  }

  /**
   * Retorna todas as unidades que ofertam determinado serviço
   */
  async getUnitsByService(serviceId: string) {
    const service = await prisma.servico.findUnique({
      where: { id: serviceId },
      include: {
        unidades: {
          where: { isAvailable: true },
          include: {
            unidade: true,
          },
        },
      },
    });

    if (!service) return null;

    return {
      service: {
        id: service.id,
        name: service.name,
        category: service.category,
        description: service.description,
      },
      units: service.unidades.filter((uss) => /santar[eé]m/i.test(uss.unidade.endereco ?? '')).map((uss) => ({
        id: Number(uss.unidade.id),
        cnes: uss.unidade.cnes,
        nome: uss.unidade.nome,
        tipo: uss.unidade.tipo,
        endereco: uss.unidade.endereco,
        bairro: uss.unidade.bairro,
        cep: uss.unidade.cep,
        telefone: uss.unidade.telefone,
        horarioFuncionamento: uss.unidade.horarioFuncionamento,
        is24h: uss.unidade.is24h,
        latitude: uss.unidade.latitude,
        longitude: uss.unidade.longitude,
        notes: uss.notes,
      })),
    };
  }
}

export const catalogService = new CatalogService();
