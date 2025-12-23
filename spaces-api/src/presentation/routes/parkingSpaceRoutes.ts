import { Router } from 'express';
import { ParkingSpaceController } from '../controllers/ParkingSpaceController';
import { AuthMiddleware } from '../middleware/auth';

const router = Router();
const parkingSpaceController = new ParkingSpaceController();
const authMiddleware = new AuthMiddleware();

// Public routes
router.get('/types', parkingSpaceController.getParkingSpaceTypes);
router.get('/statuses', parkingSpaceController.getParkingSpaceStatuses);
router.get('/search', parkingSpaceController.searchParkingSpaces);
router.get('/search/address', parkingSpaceController.searchParkingSpacesByAddress);
router.get('/available', parkingSpaceController.getAvailableParkingSpaces);
router.get('/:id', parkingSpaceController.getParkingSpace);

// Protected routes (require authentication)
router.use(authMiddleware.authenticate);

// Owner/Admin routes
router.post('/', authMiddleware.requireOwnerOrAdmin, parkingSpaceController.createParkingSpace);
router.put('/:id', authMiddleware.requireOwnerOrAdmin, parkingSpaceController.updateParkingSpace);
router.delete('/:id', authMiddleware.requireOwnerOrAdmin, parkingSpaceController.deleteParkingSpace);
router.get('/my/list', parkingSpaceController.getMyParkingSpaces);

// Admin only routes
router.get('/stats/overview', authMiddleware.requireAdmin, parkingSpaceController.getParkingSpaceStats);

export default router;
