import { Router } from 'express';
import { healthUnitController } from '../controllers/healthUnitController';

const router = Router();

// GET /api/units/nearby - Busca unidades ordenadas por proximidade com PostGIS
router.get('/catalog', (req, res) => healthUnitController.getCatalog(req, res));
router.get('/nearby', (req, res) => healthUnitController.getNearby(req, res));

// GET /api/units/:id - Detalhes completos de uma unidade
router.get('/:id', (req, res) => healthUnitController.getById(req, res));

export default router;
