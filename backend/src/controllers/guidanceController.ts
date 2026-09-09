import { Request, Response } from 'express';
import { z } from 'zod';
import { guidanceService } from '../services/guidanceService';

const evaluateGuidanceSchema = z.object({
  symptomIds: z.array(z.string()).min(1, 'Selecione ao menos um sintoma para receber orientação'),
  durationDays: z.number().int().nonnegative().optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  radiusKm: z.number().positive().max(200).optional(),
});

export class GuidanceController {
  /**
   * GET /api/guidance/symptoms
   * Retorna lista de sintomas organizados por categoria
   */
  async getSymptoms(_req: Request, res: Response) {
    try {
      const data = guidanceService.getSymptomsCatalog();
      return res.json({
        success: true,
        data,
      });
    } catch (error) {
      console.error('Erro ao listar sintomas:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao carregar sintomas.',
      });
    }
  }

  /**
   * POST /api/guidance/evaluate
   * Avalia os sintomas informados e retorna a recomendação com unidades próximas
   */
  async evaluate(req: Request, res: Response) {
    try {
      const validation = evaluateGuidanceSchema.safeParse(req.body);
      if (!validation.success) {
        return res.status(400).json({
          success: false,
          errors: validation.error.errors.map((e) => e.message),
        });
      }

      const result = await guidanceService.evaluateOrientation(validation.data);

      return res.json({
        success: true,
        data: result,
      });
    } catch (error) {
      console.error('Erro ao avaliar orientação:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro ao processar a orientação em saúde.',
      });
    }
  }
}

export const guidanceController = new GuidanceController();
