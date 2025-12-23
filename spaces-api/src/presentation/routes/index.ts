import { Router } from 'express';
import authRoutes from './authRoutes';
import parkingSpaceRoutes from './parkingSpaceRoutes';
import bookingRoutes from './bookingRoutes';

const router = Router();

// API routes
router.use('/auth', authRoutes);
router.use('/parking-spaces', parkingSpaceRoutes);
router.use('/bookings', bookingRoutes);

// API info endpoint
router.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Moto Rental API v1',
    version: '1.0.0',
    endpoints: {
      auth: {
        register: 'POST /api/v1/auth/register',
        login: 'POST /api/v1/auth/login',
        refreshToken: 'POST /api/v1/auth/refresh-token',
        logout: 'POST /api/v1/auth/logout',
        changePassword: 'POST /api/v1/auth/change-password',
        resetPassword: 'POST /api/v1/auth/reset-password',
        profile: 'GET /api/v1/auth/profile',
      },
      parkingSpaces: {
        create: 'POST /api/v1/parking-spaces',
        getById: 'GET /api/v1/parking-spaces/:id',
        update: 'PUT /api/v1/parking-spaces/:id',
        delete: 'DELETE /api/v1/parking-spaces/:id',
        search: 'GET /api/v1/parking-spaces/search',
        searchByAddress: 'GET /api/v1/parking-spaces/search/address',
        available: 'GET /api/v1/parking-spaces/available',
        myParkingSpaces: 'GET /api/v1/parking-spaces/my/list',
        types: 'GET /api/v1/parking-spaces/types',
        statuses: 'GET /api/v1/parking-spaces/statuses',
        stats: 'GET /api/v1/parking-spaces/stats/overview',
      },
      bookings: {
        create: 'POST /api/v1/bookings',
        getById: 'GET /api/v1/bookings/:id',
        update: 'PUT /api/v1/bookings/:id',
        delete: 'DELETE /api/v1/bookings/:id',
        myBookings: 'GET /api/v1/bookings/my',
        confirm: 'POST /api/v1/bookings/:id/confirm',
        start: 'POST /api/v1/bookings/:id/start',
        complete: 'POST /api/v1/bookings/:id/complete',
        cancel: 'POST /api/v1/bookings/:id/cancel',
        parkingSpaceBookings: 'GET /api/v1/bookings/parking-space/:parkingSpaceId',
        stats: 'GET /api/v1/bookings/stats',
      },
    },
    documentation: 'https://docs.moto-rental-api.com',
  });
});

export default router;
