import { Request, Response } from 'express';
import { catalogService } from '../services/catalogService';

export class CatalogController {
  /**
   * GET /api/vaccines
   */
  async getVaccines(_req: Request, res: Response) {
    try {
      const vaccines = await catalogService.getVaccines();
      return res.json({
        success: true,
        count: vaccines.length,
        data: vaccines,
      });
    } catch (error) {
      console.error('Erro ao listar vacinas:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao consultar vacinas.',
      });
    }
  }

  /**
   * GET /api/vaccines/:id/units
   */
  async getUnitsByVaccine(req: Request, res: Response) {
    try {
      const { id } = req.params;
      const result = await catalogService.getUnitsByVaccine(id);

      if (!result) {
        return res.status(404).json({
          success: false,
          error: 'Vacina não encontrada.',
        });
      }

      return res.json({
        success: true,
        data: result,
      });
    } catch (error) {
      console.error('Erro ao listar unidades por vacina:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao buscar unidades com a vacina.',
      });
    }
  }

  /**
   * GET /api/services
   */
  async getServices(_req: Request, res: Response) {
    try {
      const services = await catalogService.getServices();
      return res.json({
        success: true,
        count: services.length,
        data: services,
      });
    } catch (error) {
      console.error('Erro ao listar serviços:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao consultar serviços.',
      });
    }
  }

  /**
   * GET /api/services/:id/units
   */
  async getUnitsByService(req: Request, res: Response) {
    try {
      const { id } = req.params;
      const result = await catalogService.getUnitsByService(id);

      if (!result) {
        return res.status(404).json({
          success: false,
          error: 'Serviço não encontrado.',
        });
      }

      return res.json({
        success: true,
        data: result,
      });
    } catch (error) {
      console.error('Erro ao listar unidades por serviço:', error);
      return res.status(500).json({
        success: false,
        error: 'Erro interno ao buscar unidades com o serviço.',
      });
    }
  }
}

export const catalogController = new CatalogController();
