import { Booking } from '../entities/Booking';

export interface IBookingRepository {
  findById(id: string): Promise<Booking | null>;
  findByUserId(userId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  findByParkingSpaceId(parkingSpaceId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  findByMotorcycleId(motorcycleId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  findByOwnerId(ownerId: string, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  findByDateRange(startDate: Date, endDate: Date, filters?: {
    status?: string;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  findByMotorcycleAndDateRange(motorcycleId: string, startDate: Date, endDate: Date): Promise<Booking[]>;
  findConflictingBookings(parkingSpaceId: string, startDate: Date, endDate: Date): Promise<Booking[]>;
  findAll(filters?: {
    status?: string;
    startDateMin?: Date;
    startDateMax?: Date;
    limit?: number;
    offset?: number;
  }): Promise<Booking[]>;
  save(booking: Booking): Promise<Booking>;
  update(booking: Booking): Promise<Booking>;
  delete(id: string): Promise<void>;
  exists(id: string): Promise<boolean>;
  count(filters?: {
    status?: string;
    userId?: string;
    motorcycleId?: string;
    ownerId?: string;
    startDateMin?: Date;
    startDateMax?: Date;
  }): Promise<number>;
  findOverdueBookings(): Promise<Booking[]>;
  findActiveBookings(): Promise<Booking[]>;
}
