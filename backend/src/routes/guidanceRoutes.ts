import { Router } from 'express';
import { guidanceController } from '../controllers/guidanceController';

const router = Router();

// GET /api/guidance/symptoms - Catálogo de sintomas por categorias
router.get('/symptoms', (req, res) => guidanceController.getSymptoms(req, res));

// POST /api/guidance/evaluate - Avaliação de sintomas e recomendação de unidade
router.post('/evaluate', (req, res) => guidanceController.evaluate(req, res));

export default router;
