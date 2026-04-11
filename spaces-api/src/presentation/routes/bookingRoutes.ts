import { Router } from 'express';
import { BookingController } from '../controllers/BookingController';
import { AuthMiddleware } from '../middleware/auth';

const router = Router();
const bookingController = new BookingController();
const authMiddleware = new AuthMiddleware();

// All booking routes require authentication
router.use(authMiddleware.authenticate);

// Booking CRUD operations
router.post('/', bookingController.createBooking);
router.get('/my', bookingController.getMyBookings);
router.get('/as-host', bookingController.getBookingsAsHost);
router.get('/stats', bookingController.getBookingStats);
// Rutas estáticas antes de /:id (si no, "parking-space" se interpreta como id)
router.get('/parking-space/:parkingSpaceId', bookingController.getParkingSpaceBookings);
router.get('/:id', bookingController.getBooking);
router.put('/:id', bookingController.updateBooking);
router.delete('/:id', bookingController.deleteBooking);

// Booking status operations
router.post('/:id/confirm', bookingController.confirmBooking);
router.post('/:id/start', bookingController.startBooking);
router.post('/:id/complete', bookingController.completeBooking);
router.post('/:id/cancel', bookingController.cancelBooking);

export default router;
