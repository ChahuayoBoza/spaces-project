import { Booking, BookingProps } from '../../domain/entities/Booking';
import { IBookingRepository } from '../../domain/repositories/IBookingRepository';
import { IParkingSpaceRepository } from '../../domain/repositories/IParkingSpaceRepository';
import { IUserRepository } from '../../domain/repositories/IUserRepository';
import { RiderVehicleVerificationRepository } from '../../infrastructure/repositories/RiderVehicleVerificationRepository';
import { BusinessLogicError } from '../../shared/errors';
import { BOOKING_STATUS, OWNER_VERIFICATION_STATUS, USER_ROLES } from '../../shared/constants';
import logger from '../../shared/utils/logger';

export interface CreateBookingData {
  userId: string;
  parkingSpaceId: string;
  startDate: Date;
  endDate: Date;
  notes?: string;
  motorcycleInfo?: {
    brand: string;
    model: string;
    licensePlate: string;
    color: string;
  };
}

export interface UpdateBookingData {
  notes?: string;
  motorcycleInfo?: {
    brand: string;
    model: string;
    licensePlate: string;
    color: string;
  };
  accessInstructions?: string;
}

export class BookingService {
  constructor(
    private readonly bookingRepository: IBookingRepository,
    private readonly parkingSpaceRepository: IParkingSpaceRepository,
    private readonly userRepository: IUserRepository,
    private readonly riderVehicleVerificationRepository: RiderVehicleVerificationRepository
  ) {}

  async createBooking(data: CreateBookingData): Promise<Booking> {
    try {
      // Validar que el usuario existe
      const user = await this.userRepository.findById(data.userId);
      if (!user) {
        throw new Error('User not found');
      }

      if (!user.isAdmin()) {
        const riderV = await this.riderVehicleVerificationRepository.findByUserId(data.userId);
        if (!riderV || riderV.status !== OWNER_VERIFICATION_STATUS.APPROVED) {
          throw new BusinessLogicError(
            'Completa la verificación de tu moto y la tarjeta de propiedad; debe estar aprobada para reservar.'
          );
        }
      }

      // Validar que el espacio existe y está disponible
      const parkingSpace = await this.parkingSpaceRepository.findById(data.parkingSpaceId);
      if (!parkingSpace) {
        throw new Error('Parking space not found');
      }

      if (!parkingSpace.isAvailable) {
        throw new Error('Parking space is not available');
      }

      // Verificar que no hay conflictos de fechas
      const conflictingBookings = await this.bookingRepository.findConflictingBookings(
        data.parkingSpaceId,
        data.startDate,
        data.endDate
      );

      if (conflictingBookings.length > 0) {
        throw new Error('Parking space is not available for the selected dates');
      }

      // Calcular precio total
      const totalDays = this.calculateTotalDays(data.startDate, data.endDate);
      const pricePerDay = parkingSpace.pricePerDay.getAmount();
      const currency = parkingSpace.pricePerDay.getCurrency();
      
      logger.info('Booking calculation debug:', {
        totalDays,
        pricePerDay,
        currency,
        pricePerDayType: typeof pricePerDay,
        isFinite: Number.isFinite(pricePerDay)
      });
      
      // Validar que los valores sean números válidos
      if (!Number.isFinite(pricePerDay) || pricePerDay <= 0) {
        throw new Error(`Invalid price per day: ${pricePerDay} (type: ${typeof pricePerDay})`);
      }
      
      const totalPrice = pricePerDay * totalDays;
      
      if (!Number.isFinite(totalPrice) || totalPrice <= 0) {
        throw new Error(`Invalid total price calculation: ${totalPrice} (type: ${typeof totalPrice})`);
      }

      // Crear la reserva
      const bookingProps: BookingProps = {
        userId: data.userId,
        parkingSpaceId: data.parkingSpaceId,
        startDate: data.startDate,
        endDate: data.endDate,
        totalDays,
        pricePerDay,
        currency,
        totalPrice,
        status: BOOKING_STATUS.PENDING,
        notes: data.notes,
        motorcycleInfo: data.motorcycleInfo,
      };

      const booking = new Booking(bookingProps);
      const savedBooking = await this.bookingRepository.save(booking);

      logger.info('Booking created successfully:', {
        bookingId: savedBooking.id,
        userId: data.userId,
        parkingSpaceId: data.parkingSpaceId,
        totalPrice: totalPrice,
        currency: currency
      });

      return savedBooking;
    } catch (error) {
      logger.error('Error creating booking:', error);
      throw error;
    }
  }

  async getBookingById(id: string, userId?: string): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // Si se proporciona userId, verificar que el usuario puede ver esta reserva
      if (userId && booking.userId !== userId) {
        // Verificar si el usuario es el owner del espacio
        const parkingSpace = await this.parkingSpaceRepository.findById(booking.parkingSpaceId);
        if (!parkingSpace || parkingSpace.ownerId !== userId) {
          throw new Error('Access denied');
        }
      }

      return booking;
    } catch (error) {
      logger.error('Error getting booking by ID:', error);
      throw error;
    }
  }

  async getUserBookings(userId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      return await this.bookingRepository.findByUserId(userId, filters);
    } catch (error) {
      logger.error('Error getting user bookings:', error);
      throw error;
    }
  }

  async getParkingSpaceBookings(
    parkingSpaceId: string,
    requesterId: string,
    filters?: {
      status?: string;
      limit?: number;
      offset?: number;
    }
  ): Promise<Booking[]> {
    try {
      const parkingSpace = await this.parkingSpaceRepository.findById(parkingSpaceId);
      if (!parkingSpace) {
        throw new Error('Parking space not found');
      }
      const requester = await this.userRepository.findById(requesterId);
      if (!requester) {
        throw new Error('User not found');
      }
      if (parkingSpace.ownerId !== requesterId && requester.role !== USER_ROLES.ADMIN) {
        throw new Error('Access denied');
      }
      return await this.bookingRepository.findByParkingSpaceId(parkingSpaceId, filters);
    } catch (error) {
      logger.error('Error getting parking space bookings:', error);
      throw error;
    }
  }

  /** Reservas en espacios cuyo dueño es [requesterId] (anfitrión / admin). */
  async getBookingsAsHost(
    requesterId: string,
    filters?: {
      status?: string;
      limit?: number;
      offset?: number;
    }
  ): Promise<Array<Record<string, unknown>>> {
    try {
      const requester = await this.userRepository.findById(requesterId);
      if (!requester) {
        throw new Error('User not found');
      }
      if (requester.role !== USER_ROLES.SPACE_OWNER && requester.role !== USER_ROLES.ADMIN) {
        throw new Error('Access denied');
      }
      const bookings = await this.bookingRepository.findByOwnerId(requesterId, filters);
      const rows: Array<Record<string, unknown>> = [];
      for (const b of bookings) {
        const ps = await this.parkingSpaceRepository.findById(b.parkingSpaceId);
        rows.push({
          ...b.toJSON(),
          parkingSpaceTitle: ps?.title ?? null,
        });
      }
      return rows;
    } catch (error) {
      logger.error('Error getting host bookings:', error);
      throw error;
    }
  }

  async updateBooking(id: string, userId: string, data: UpdateBookingData): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // Verificar que el usuario puede modificar esta reserva
      if (booking.userId !== userId) {
        throw new Error('Access denied');
      }

      // Solo permitir modificaciones en reservas pendientes o confirmadas
      if (!booking.canBeCancelled()) {
        throw new Error('Cannot modify booking in current status');
      }

      // Actualizar campos
      if (data.notes !== undefined) {
        booking.updateNotes(data.notes);
      }

      if (data.motorcycleInfo) {
        booking.updateMotorcycleInfo(data.motorcycleInfo);
      }

      if (data.accessInstructions) {
        booking.updateAccessInstructions(data.accessInstructions);
      }

      return await this.bookingRepository.update(booking);
    } catch (error) {
      logger.error('Error updating booking:', error);
      throw error;
    }
  }

  async confirmBooking(id: string, userId: string): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      const parkingSpace = await this.parkingSpaceRepository.findById(booking.parkingSpaceId);
      if (!parkingSpace) {
        throw new Error('Parking space not found');
      }

      const requester = await this.userRepository.findById(userId);
      if (!requester) {
        throw new Error('User not found');
      }

      const isOwner = parkingSpace.ownerId === userId;
      const isAdmin = requester.role === USER_ROLES.ADMIN;
      if (!isOwner && !isAdmin) {
        throw new Error('Access denied');
      }

      if (!booking.isPending()) {
        throw new Error('Only pending bookings can be confirmed');
      }

      booking.confirm();
      return await this.bookingRepository.update(booking);
    } catch (error) {
      logger.error('Error confirming booking:', error);
      throw error;
    }
  }

  async startBooking(id: string, userId: string): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // Verificar que el usuario puede iniciar esta reserva
      if (booking.userId !== userId) {
        throw new Error('Access denied');
      }

      booking.start();
      return await this.bookingRepository.update(booking);
    } catch (error) {
      logger.error('Error starting booking:', error);
      throw error;
    }
  }

  async completeBooking(id: string, userId: string): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // Verificar que el usuario puede completar esta reserva
      if (booking.userId !== userId) {
        throw new Error('Access denied');
      }

      booking.complete();
      return await this.bookingRepository.update(booking);
    } catch (error) {
      logger.error('Error completing booking:', error);
      throw error;
    }
  }

  async cancelBooking(id: string, userId: string, reason?: string): Promise<Booking> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      const parkingSpace = await this.parkingSpaceRepository.findById(booking.parkingSpaceId);
      const requester = await this.userRepository.findById(userId);
      if (!requester) {
        throw new Error('User not found');
      }

      if (booking.userId === userId) {
        if (!booking.canBeCancelled()) {
          throw new Error('Cannot cancel booking in current status');
        }
        booking.cancel(reason);
        return await this.bookingRepository.update(booking);
      }

      if (parkingSpace && parkingSpace.ownerId === userId) {
        if (!booking.isPending()) {
          throw new Error('Host can only reject pending bookings');
        }
        booking.cancel(reason ?? 'Rejected by host');
        return await this.bookingRepository.update(booking);
      }

      if (requester.role === USER_ROLES.ADMIN) {
        booking.cancel(reason);
        return await this.bookingRepository.update(booking);
      }

      throw new Error('Access denied');
    } catch (error) {
      logger.error('Error cancelling booking:', error);
      throw error;
    }
  }

  async deleteBooking(id: string, userId: string): Promise<void> {
    try {
      const booking = await this.bookingRepository.findById(id);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // Verificar que el usuario puede eliminar esta reserva
      if (booking.userId !== userId) {
        throw new Error('Access denied');
      }

      // Solo permitir eliminación de reservas canceladas o completadas
      if (booking.isActive() || booking.isConfirmed()) {
        throw new Error('Cannot delete active or confirmed bookings');
      }

      await this.bookingRepository.delete(id);
    } catch (error) {
      logger.error('Error deleting booking:', error);
      throw error;
    }
  }

  async getBookingStats(userId?: string): Promise<{
    total: number;
    pending: number;
    confirmed: number;
    active: number;
    completed: number;
    cancelled: number;
  }> {
    try {
      const filters = userId ? { userId } : undefined;
      
      const [total, pending, confirmed, active, completed, cancelled] = await Promise.all([
        this.bookingRepository.count(filters),
        this.bookingRepository.count({ ...filters, status: BOOKING_STATUS.PENDING }),
        this.bookingRepository.count({ ...filters, status: BOOKING_STATUS.CONFIRMED }),
        this.bookingRepository.count({ ...filters, status: BOOKING_STATUS.ACTIVE }),
        this.bookingRepository.count({ ...filters, status: BOOKING_STATUS.COMPLETED }),
        this.bookingRepository.count({ ...filters, status: BOOKING_STATUS.CANCELLED }),
      ]);

      return {
        total,
        pending,
        confirmed,
        active,
        completed,
        cancelled,
      };
    } catch (error) {
      logger.error('Error getting booking stats:', error);
      throw error;
    }
  }

  private calculateTotalDays(startDate: Date, endDate: Date): number {
    const diffTime = endDate.getTime() - startDate.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }
}
