import { Router } from 'express';
import { AuthController } from '../controllers/AuthController';
import { AuthMiddleware } from '../middleware/auth';
import { authRateLimit } from '../middleware/rateLimiter';

const router = Router();
const authController = new AuthController();
const authMiddleware = new AuthMiddleware();

// Public routes
router.post('/register', authRateLimit, authController.register);
router.post('/login', authRateLimit, authController.login);
router.post('/refresh-token', authController.refreshToken);
router.post('/reset-password', authRateLimit, authController.resetPassword);

// Protected routes
router.post('/logout', authMiddleware.authenticate, authController.logout);
router.post('/change-password', authMiddleware.authenticate, authController.changePassword);
router.get('/profile', authMiddleware.authenticate, authController.getProfile);

export default router;
