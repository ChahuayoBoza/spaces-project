import { ParkingSpace } from '../entities/ParkingSpace';
import { Location } from '../value-objects/Location';
import { Money } from '../value-objects/Money';

export interface IParkingSpaceRepository {
  findById(id: string): Promise<ParkingSpace | null>;
  findByOwnerId(ownerId: string, filters?: {
    status?: string;
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]>;
  findByLocation(location: Location, radiusKm: number, filters?: {
    type?: string;
    priceMin?: number;
    priceMax?: number;
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]>;
  findByType(type: string, filters?: {
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]>;
  findByPriceRange(priceMin: Money, priceMax: Money, filters?: {
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]>;
  findAll(filters?: {
    status?: string;
    isAvailable?: boolean;
    type?: string;
    brand?: string;
    yearMin?: number;
    yearMax?: number;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]>;
  save(motorcycle: ParkingSpace): Promise<ParkingSpace>;
  update(motorcycle: ParkingSpace): Promise<ParkingSpace>;
  delete(id: string): Promise<void>;
  exists(id: string): Promise<boolean>;
  count(filters?: {
    status?: string;
    isAvailable?: boolean;
    type?: string;
    brand?: string;
    yearMin?: number;
    yearMax?: number;
  }): Promise<number>;
  findAvailableInDateRange(startDate: Date, endDate: Date, location?: Location, radiusKm?: number): Promise<ParkingSpace[]>;
}
