import { Router } from 'express';

import { RiderVehicleVerificationController } from '../controllers/RiderVehicleVerificationController';
import { AuthMiddleware } from '../middleware/auth';

const router = Router();
const authMiddleware = new AuthMiddleware();
const controller = new RiderVehicleVerificationController();

router.get('/me', authMiddleware.authenticate, controller.getMine);

router.put('/me', authMiddleware.authenticate, ...controller.upsertMine);

export default router;
