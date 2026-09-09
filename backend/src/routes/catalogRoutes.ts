import { Router } from 'express';
import { catalogController } from '../controllers/catalogController';

const router = Router();

// Vacinas
router.get('/vaccines', (req, res) => catalogController.getVaccines(req, res));
router.get('/vaccines/:id/units', (req, res) => catalogController.getUnitsByVaccine(req, res));

// Serviços
router.get('/services', (req, res) => catalogController.getServices(req, res));
router.get('/services/:id/units', (req, res) => catalogController.getUnitsByService(req, res));

export default router;
