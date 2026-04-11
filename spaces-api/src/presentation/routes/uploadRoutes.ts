import { Router } from 'express';
import { UploadController, parkingImageUpload } from '../controllers/UploadController';
import { AuthMiddleware } from '../middleware/auth';

const router = Router();
const authMiddleware = new AuthMiddleware();
const uploadController = new UploadController();

/** POST multipart campo `file` — requiere propietario o admin (mismo criterio que publicar espacio). */
router.post(
  '/image',
  authMiddleware.authenticate,
  authMiddleware.requireOwnerOrAdmin,
  parkingImageUpload.single('file'),
  uploadController.uploadParkingImage,
);

export default router;
