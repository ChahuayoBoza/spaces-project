import { Router } from 'express';
import { GeocodingController } from '../controllers/GeocodingController';

const router = Router();
const geocodingController = new GeocodingController();

/** Público: autocompletado de direcciones (Photon / OSM). */
router.get('/suggestions', geocodingController.suggest);

export default router;
