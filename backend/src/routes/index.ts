import { Router } from 'express';
import guidanceRoutes from './guidanceRoutes';
import healthUnitRoutes from './healthUnitRoutes';
import catalogRoutes from './catalogRoutes';

const router = Router();

router.use('/guidance', guidanceRoutes);
router.use('/units', healthUnitRoutes);
router.use('/catalog', catalogRoutes);

export default router;
