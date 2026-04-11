import { Request, Response, NextFunction } from 'express';
import { BookingService } from '../../application/services/BookingService';
import { BookingRepository } from '../../infrastructure/repositories/BookingRepository';
import { ParkingSpaceRepository } from '../../infrastructure/repositories/ParkingSpaceRepository';
import { RiderVehicleVerificationRepository } from '../../infrastructure/repositories/RiderVehicleVerificationRepository';
import { UserRepository } from '../../infrastructure/repositories/UserRepository';
import { ResponseHelper } from '../../shared/utils/response';
import { validate, commonSchemas } from '../../shared/utils/validation';
import Joi from 'joi';
import logger from '../../shared/utils/logger';

export class BookingController {
  private bookingService: BookingService;

  constructor() {
    const bookingRepository = new BookingRepository();
    const parkingSpaceRepository = new ParkingSpaceRepository();
    const userRepository = new UserRepository();
    const riderVehicleVerificationRepository = new RiderVehicleVerificationRepository();
    this.bookingService = new BookingService(
      bookingRepository,
      parkingSpaceRepository,
      userRepository,
      riderVehicleVerificationRepository
    );
  }

  // Validation schemas
  private readonly createBookingSchema = Joi.object({
    parkingSpaceId: Joi.string().uuid().required(),
    startDate: Joi.date().iso().greater('now').required(),
    endDate: Joi.date().iso().greater(Joi.ref('startDate')).required(),
    notes: Joi.string().max(500).optional(),
    motorcycleInfo: Joi.object({
      brand: Joi.string().min(2).max(50).required(),
      model: Joi.string().min(2).max(50).required(),
      licensePlate: Joi.string().min(2).max(20).required(),
      color: Joi.string().min(2).max(30).required(),
    }).optional(),
  });

  private readonly updateBookingSchema = Joi.object({
    notes: Joi.string().max(500).optional(),
    motorcycleInfo: Joi.object({
      brand: Joi.string().min(2).max(50).required(),
      model: Joi.string().min(2).max(50).required(),
      licensePlate: Joi.string().min(2).max(20).required(),
      color: Joi.string().min(2).max(30).required(),
    }).optional(),
    accessInstructions: Joi.string().max(500).optional(),
  });

  private readonly cancelBookingSchema = Joi.object({
    reason: Joi.string().max(200).optional(),
  });

  // Controller methods
  public createBooking = [
    validate(this.createBookingSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const userId = (req as any).user.userId;
        const bookingData = {
          ...req.body,
          userId,
        };

        const booking = await this.bookingService.createBooking(bookingData);
        
        ResponseHelper.created(res, booking.toJSON(), 'Booking created successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public getBooking = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user?.userId;
      
      const booking = await this.bookingService.getBookingById(id, userId);
      
      ResponseHelper.success(res, booking.toJSON(), 'Booking retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public updateBooking = [
    validate(this.updateBookingSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { id } = req.params;
        const userId = (req as any).user.userId;
        
        const booking = await this.bookingService.updateBooking(id, userId, req.body);
        
        ResponseHelper.success(res, booking.toJSON(), 'Booking updated successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public confirmBooking = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user.userId;
      
      const booking = await this.bookingService.confirmBooking(id, userId);
      
      ResponseHelper.success(res, booking.toJSON(), 'Booking confirmed successfully');
    } catch (error) {
      next(error);
    }
  };

  public startBooking = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user.userId;
      
      const booking = await this.bookingService.startBooking(id, userId);
      
      ResponseHelper.success(res, booking.toJSON(), 'Booking started successfully');
    } catch (error) {
      next(error);
    }
  };

  public completeBooking = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user.userId;
      
      const booking = await this.bookingService.completeBooking(id, userId);
      
      ResponseHelper.success(res, booking.toJSON(), 'Booking completed successfully');
    } catch (error) {
      next(error);
    }
  };

  public cancelBooking = [
    validate(this.cancelBookingSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { id } = req.params;
        const userId = (req as any).user.userId;
        const { reason } = req.body;
        
        const booking = await this.bookingService.cancelBooking(id, userId, reason);
        
        ResponseHelper.success(res, booking.toJSON(), 'Booking cancelled successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public deleteBooking = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user.userId;
      
      await this.bookingService.deleteBooking(id, userId);
      
      ResponseHelper.noContent(res, 'Booking deleted successfully');
    } catch (error) {
      next(error);
    }
  };

  public getMyBookings = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user.userId;
      const { status, limit, offset } = req.query;
      
      const bookings = await this.bookingService.getUserBookings(userId, {
        status: status as string,
        limit: limit ? Number.parseInt(limit as string) : undefined,
        offset: offset ? Number.parseInt(offset as string) : undefined,
      });
      
      ResponseHelper.success(res, bookings.map(b => b.toJSON()), 'Bookings retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public getParkingSpaceBookings = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { parkingSpaceId } = req.params;
      const { status, limit, offset } = req.query;
      const userId = (req as any).user.userId;

      const bookings = await this.bookingService.getParkingSpaceBookings(
        parkingSpaceId,
        userId,
        {
          status: status as string,
          limit: limit ? Number.parseInt(limit as string) : undefined,
          offset: offset ? Number.parseInt(offset as string) : undefined,
        }
      );

      ResponseHelper.success(res, bookings.map(b => b.toJSON()), 'Parking space bookings retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public getBookingsAsHost = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user.userId;
      const { status, limit, offset } = req.query;

      const rows = await this.bookingService.getBookingsAsHost(userId, {
        status: status as string,
        limit: limit ? Number.parseInt(limit as string) : undefined,
        offset: offset ? Number.parseInt(offset as string) : undefined,
      });

      ResponseHelper.success(res, rows, 'Host bookings retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public getBookingStats = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user?.userId; // Optional for admin access
      const stats = await this.bookingService.getBookingStats(userId);
      
      ResponseHelper.success(res, stats, 'Booking statistics retrieved successfully');
    } catch (error) {
      next(error);
    }
  };
}
