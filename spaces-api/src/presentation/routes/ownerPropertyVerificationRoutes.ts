import { Router } from 'express';

import { OwnerPropertyVerificationController } from '../controllers/OwnerPropertyVerificationController';
import { AuthMiddleware } from '../middleware/auth';

const router = Router();
const authMiddleware = new AuthMiddleware();
const controller = new OwnerPropertyVerificationController();

router.get(
  '/me',
  authMiddleware.authenticate,
  authMiddleware.requireOwnerOrAdmin,
  controller.getMine,
);

router.put(
  '/me',
  authMiddleware.authenticate,
  authMiddleware.requireOwnerOrAdmin,
  ...controller.upsertMine,
);

export default router;
