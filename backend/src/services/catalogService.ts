import prisma from '../config/database';

export class CatalogService {
  /**
   * Retorna todas as vacinas cadastradas e quantas unidades a possuem em estoque
   */
  async getVaccines() {
    const vaccines = await prisma.vaccine.findMany({
      orderBy: { name: 'asc' },
      include: {
        _count: {
          select: {
            healthUnits: {
              where: { inStock: true },
            },
          },
        },
      },
    });

    return vaccines.map((v) => ({
      id: v.id,
      name: v.name,
      targetGroup: v.targetGroup,
      description: v.description,
      availableUnitsCount: v._count.healthUnits,
    }));
  }

  /**
   * Retorna todas as unidades que possuem uma vacina específica em estoque
   */
  async getUnitsByVaccine(vaccineId: string) {
    const vaccine = await prisma.vaccine.findUnique({
      where: { id: vaccineId },
      include: {
        healthUnits: {
          where: { inStock: true },
          include: {
            healthUnit: true,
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
      units: vaccine.healthUnits.map((hu) => ({
        id: hu.healthUnit.id,
        name: hu.healthUnit.name,
        tradeName: hu.healthUnit.tradeName,
        type: hu.healthUnit.type,
        address: hu.healthUnit.address,
        number: hu.healthUnit.number,
        neighborhood: hu.healthUnit.neighborhood,
        city: hu.healthUnit.city,
        state: hu.healthUnit.state,
        phone: hu.healthUnit.phone,
        openingHours: hu.healthUnit.openingHours,
        is24Hours: hu.healthUnit.is24Hours,
        latitude: hu.healthUnit.latitude,
        longitude: hu.healthUnit.longitude,
      })),
    };
  }

  /**
   * Retorna todos os serviços de saúde categorizados
   */
  async getServices() {
    const services = await prisma.service.findMany({
      orderBy: [{ category: 'asc' }, { name: 'asc' }],
      include: {
        _count: {
          select: {
            healthUnits: {
              where: { isAvailable: true },
            },
          },
        },
      },
    });

    return services.map((s) => ({
      id: s.id,
      name: s.name,
      category: s.category,
      description: s.description,
      availableUnitsCount: s._count.healthUnits,
    }));
  }

  /**
   * Retorna todas as unidades que ofertam determinado serviço
   */
  async getUnitsByService(serviceId: string) {
    const service = await prisma.service.findUnique({
      where: { id: serviceId },
      include: {
        healthUnits: {
          where: { isAvailable: true },
          include: {
            healthUnit: true,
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
      units: service.healthUnits.map((hu) => ({
        id: hu.healthUnit.id,
        name: hu.healthUnit.name,
        tradeName: hu.healthUnit.tradeName,
        type: hu.healthUnit.type,
        address: hu.healthUnit.address,
        number: hu.healthUnit.number,
        neighborhood: hu.healthUnit.neighborhood,
        city: hu.healthUnit.city,
        state: hu.healthUnit.state,
        phone: hu.healthUnit.phone,
        openingHours: hu.healthUnit.openingHours,
        is24Hours: hu.healthUnit.is24Hours,
        latitude: hu.healthUnit.latitude,
        longitude: hu.healthUnit.longitude,
        notes: hu.notes,
      })),
    };
  }
}

export const catalogService = new CatalogService();
