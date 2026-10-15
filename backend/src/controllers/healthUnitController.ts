import { Request, Response } from 'express';
import { z } from 'zod';
import { healthUnitService } from '../services/healthUnitService';

const nearbyQuerySchema = z.object({
  latitude: z.coerce.number().min(-90).max(90),
  longitude: z.coerce.number().min(-180).max(180),
  radiusKm: z.coerce.number().positive().max(200).optional().default(30),
  tipo: z.string().optional(),
  serviceId: z.string().uuid().optional(),
  vaccineId: z.string().uuid().optional(),
  search: z.string().optional(),
  limit: z.coerce.number().int().positive().max(100).optional().default(50),
});

export class HealthUnitController {
  /** GET /api/units/catalog — full catalog with conditional ETag refresh. */
  async getCatalog(req: Request, res: Response) {
    try {
      const units = await healthUnitService.getCatalog();
      const { createHash } = await import('crypto');
      const body = JSON.stringify(units);
      const etag = `W/\"${createHash('sha256').update(body).digest('hex')}\"`;
      res.setHeader('ETag', etag);
      res.setHeader('Cache-Control', 'no-cache');
      if (req.headers['if-none-match'] === etag) return res.status(304).end();
      return res.json({ success: true, data: units });
    } catch (error) {
      console.error('Erro ao sincronizar catálogo de unidades:', error);
      return res.status(500).json({ success: false, error: 'Erro ao sincronizar unidades.' });
    }
  }

  /**
   * GET /api/units/nearby
   * Busca unidades no raio de distância do usuário
   */
  async getNearby(req: Request, res: Response) {
    try {
      const validation = nearbyQuerySchema.safeParse(req.query);
      if (!validation.success) {
        return res.status(400).json({
          success: false,
          errors: validation.error.errors.map((e) => `${e.path.join('.')}: ${e.message}`),
        });
      }

      const units = await healthUnitService.findNearby(validation.data);

      return res.json({
        success: true,
        count: units.length,
        data: units,
      });
    } catch (error) {
      console.error('Erro ao buscar unidades próximas:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro ao buscar unidades de saúde.',
      });
    }
  }

  /**
   * GET /api/units/:id
   * Detalhes de uma unidade incluindo serviços e vacinas
   */
  async getById(req: Request, res: Response) {
    try {
      let id: bigint;
      try {
        if (!/^\d+$/.test(req.params.id)) throw new Error('invalid id');
        id = BigInt(req.params.id);
      } catch {
        return res.status(400).json({
          success: false,
          error: 'ID da unidade inválido. Deve ser um número inteiro positivo.',
        });
      }

      const unit = await healthUnitService.getUnitById(id);

      if (!unit) {
        return res.status(404).json({
          success: false,
          error: 'Unidade de saúde não encontrada.',
        });
      }

      return res.json({
        success: true,
        data: unit,
      });
    } catch (error) {
      console.error('Erro ao obter detalhes da unidade:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao consultar unidade de saúde.',
      });
    }
  }
}

export const healthUnitController = new HealthUnitController();
