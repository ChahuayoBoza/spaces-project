import { Knex } from 'knex';
import { Booking, BookingProps } from '../../domain/entities/Booking';
import { IBookingRepository } from '../../domain/repositories/IBookingRepository';
import DatabaseConnection from '../database/connection';
import logger from '../../shared/utils/logger';

export class BookingRepository implements IBookingRepository {
  private readonly db: Knex;

  constructor() {
    this.db = DatabaseConnection.getInstance();
  }

  async findById(id: string): Promise<Booking | null> {
    try {
      const bookingData = await this.db('bookings').where('id', id).first();
      return bookingData ? this.mapToEntity(bookingData) : null;
    } catch (error) {
      logger.error('Error finding booking by ID:', error);
      throw error;
    }
  }

  async findByUserId(userId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings').where('user_id', userId);

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by user ID:', error);
      throw error;
    }
  }

  async findByParkingSpaceId(parkingSpaceId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings').where('parking_space_id', parkingSpaceId);

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by parking space ID:', error);
      throw error;
    }
  }

  async findByMotorcycleId(motorcycleId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings').where('motorcycle_id', motorcycleId);

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by motorcycle ID:', error);
      throw error;
    }
  }

  async findByOwnerId(ownerId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings')
        .join('parking_spaces', 'bookings.parking_space_id', 'parking_spaces.id')
        .where('parking_spaces.owner_id', ownerId)
        .select('bookings.*');

      if (filters) {
        if (filters.status) {
          query = query.where('bookings.status', filters.status);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('bookings.created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by owner ID:', error);
      throw error;
    }
  }

  async findByDateRange(startDate: Date, endDate: Date, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings')
        .whereBetween('start_date', [startDate, endDate])
        .orWhereBetween('end_date', [startDate, endDate])
        .orWhere(function() {
          this.where('start_date', '<=', startDate)
            .where('end_date', '>=', endDate);
        });

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by date range:', error);
      throw error;
    }
  }

  async findByMotorcycleAndDateRange(motorcycleId: string, startDate: Date, endDate: Date): Promise<Booking[]> {
    try {
      const bookingsData = await this.db('bookings')
        .where('motorcycle_id', motorcycleId)
        .where(function() {
          this.whereBetween('start_date', [startDate, endDate])
            .orWhereBetween('end_date', [startDate, endDate])
            .orWhere(function() {
              this.where('start_date', '<=', startDate)
                .where('end_date', '>=', endDate);
            });
        })
        .orderBy('created_at', 'desc');

      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings by motorcycle and date range:', error);
      throw error;
    }
  }

  async findActiveBookingsByParkingSpace(parkingSpaceId: string): Promise<Booking[]> {
    try {
      const bookingsData = await this.db('bookings')
        .where('parking_space_id', parkingSpaceId)
        .whereIn('status', ['confirmed', 'active'])
        .orderBy('start_date', 'asc');

      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding active bookings by parking space:', error);
      throw error;
    }
  }

  async findOverdueBookings(): Promise<Booking[]> {
    try {
      const now = new Date();
      const bookingsData = await this.db('bookings')
        .where('status', 'active')
        .where('end_date', '<', now)
        .orderBy('end_date', 'asc');

      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding overdue bookings:', error);
      throw error;
    }
  }

  async findActiveBookings(): Promise<Booking[]> {
    try {
      const bookingsData = await this.db('bookings')
        .where('status', 'active')
        .orderBy('start_date', 'asc');

      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding active bookings:', error);
      throw error;
    }
  }

  async findConflictingBookings(parkingSpaceId: string, startDate: Date, endDate: Date): Promise<Booking[]> {
    try {
      const bookingsData = await this.db('bookings')
        .where('parking_space_id', parkingSpaceId)
        .whereIn('status', ['confirmed', 'active'])
        .where(function() {
          this.whereBetween('start_date', [startDate, endDate])
            .orWhereBetween('end_date', [startDate, endDate])
            .orWhere(function() {
              this.where('start_date', '<=', startDate)
                .where('end_date', '>=', endDate);
            });
        });

      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding conflicting bookings:', error);
      throw error;
    }
  }

  async findAll(filters?: {
    status?: string;
    startDateMin?: Date;
    startDateMax?: Date;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]> {
    try {
      let query = this.db('bookings');

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.startDateMin) {
          query = query.where('start_date', '>=', filters.startDateMin);
        }
        if (filters.startDateMax) {
          query = query.where('start_date', '<=', filters.startDateMax);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const bookingsData = await query.orderBy('created_at', 'desc');
      return bookingsData.map(bookingData => this.mapToEntity(bookingData));
    } catch (error) {
      logger.error('Error finding bookings:', error);
      throw error;
    }
  }

  async save(booking: Booking): Promise<Booking> {
    try {
      const bookingData = this.mapToDatabase(booking);
      const [savedBooking] = await this.db('bookings').insert(bookingData).returning('*');
      return this.mapToEntity(savedBooking);
    } catch (error) {
      logger.error('Error saving booking:', error);
      throw error;
    }
  }

  async update(booking: Booking): Promise<Booking> {
    try {
      const bookingData = this.mapToDatabase(booking);
      const [updatedBooking] = await this.db('bookings')
        .where('id', booking.id)
        .update({
          ...bookingData,
          updated_at: new Date(),
        })
        .returning('*');
      return this.mapToEntity(updatedBooking);
    } catch (error) {
      logger.error('Error updating booking:', error);
      throw error;
    }
  }

  async delete(id: string): Promise<void> {
    try {
      await this.db('bookings').where('id', id).del();
    } catch (error) {
      logger.error('Error deleting booking:', error);
      throw error;
    }
  }

  async exists(id: string): Promise<boolean> {
    try {
      const count = await this.db('bookings').where('id', id).count('* as count').first();
      return Number.parseInt(count?.count as string) > 0;
    } catch (error) {
      logger.error('Error checking booking existence:', error);
      throw error;
    }
  }

  async count(filters?: {
    status?: string;
    userId?: string;
    motorcycleId?: string;
    ownerId?: string;
    startDateMin?: Date;
    startDateMax?: Date;
  }): Promise<number> {
    try {
      let query = this.db('bookings');

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.userId) {
          query = query.where('user_id', filters.userId);
        }
        if (filters.motorcycleId) {
          query = query.where('motorcycle_id', filters.motorcycleId);
        }
        if (filters.ownerId) {
          query = query
            .join('parking_spaces', 'bookings.parking_space_id', 'parking_spaces.id')
            .where('parking_spaces.owner_id', filters.ownerId);
        }
        if (filters.startDateMin) {
          query = query.where('start_date', '>=', filters.startDateMin);
        }
        if (filters.startDateMax) {
          query = query.where('start_date', '<=', filters.startDateMax);
        }
      }

      const result = await query.count('* as count').first();
      return Number.parseInt(result?.count as string);
    } catch (error) {
      logger.error('Error counting bookings:', error);
      throw error;
    }
  }

  private mapToEntity(bookingData: any): Booking {
    const bookingProps: BookingProps = {
      id: bookingData.id,
      userId: bookingData.user_id,
      parkingSpaceId: bookingData.parking_space_id,
      startDate: new Date(bookingData.start_date),
      endDate: new Date(bookingData.end_date),
      totalDays: Number.parseInt(bookingData.total_days),
      pricePerDay: Number.parseFloat(bookingData.price_per_day),
      currency: bookingData.currency,
      totalPrice: Number.parseFloat(bookingData.total_price),
      status: bookingData.status,
      notes: bookingData.notes,
      motorcycleInfo: this.parseJsonObject(bookingData.motorcycle_info),
      accessInstructions: bookingData.access_instructions,
      createdAt: bookingData.created_at,
      updatedAt: bookingData.updated_at,
    };

    return new Booking(bookingProps, { skipDateValidation: true });
  }

  private mapToDatabase(booking: Booking): any {
    return {
      id: booking.id,
      user_id: booking.userId,
      parking_space_id: booking.parkingSpaceId,
      start_date: booking.startDate,
      end_date: booking.endDate,
      total_days: booking.totalDays,
      price_per_day: booking.pricePerDay.getAmount(),
      currency: booking.pricePerDay.getCurrency(),
      total_price: booking.totalPrice.getAmount(),
      status: booking.status,
      notes: booking.notes,
      motorcycle_info: booking.motorcycleInfo ? JSON.stringify(booking.motorcycleInfo) : null,
      access_instructions: booking.accessInstructions,
      created_at: booking.createdAt,
      updated_at: booking.updatedAt,
    };
  }

  private parseJsonObject(value: any): any {
    if (!value) return undefined;
    if (typeof value === 'object') return value;
    if (typeof value === 'string') {
      try {
        return JSON.parse(value);
      } catch (error) {
        logger.warn('Failed to parse JSON object:', value);
        return undefined;
      }
    }
    return undefined;
  }
}
