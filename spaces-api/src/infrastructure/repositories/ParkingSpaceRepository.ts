import { Knex } from 'knex';
import { ParkingSpace, ParkingSpaceProps } from '../../domain/entities/ParkingSpace';
import { Location } from '../../domain/value-objects/Location';
import { Money } from '../../domain/value-objects/Money';
import { IParkingSpaceRepository } from '../../domain/repositories/IParkingSpaceRepository';
import DatabaseConnection from '../database/connection';
import logger from '../../shared/utils/logger';

export class ParkingSpaceRepository implements IParkingSpaceRepository {
  private db: Knex;

  constructor() {
    this.db = DatabaseConnection.getInstance();
  }

  async findById(id: string): Promise<ParkingSpace | null> {
    try {
      const motorcycleData = await this.db('parking_spaces').where('id', id).first();
      return motorcycleData ? this.mapToEntity(motorcycleData) : null;
    } catch (error) {
      logger.error('Error finding motorcycle by ID:', error);
      throw error;
    }
  }

  async findByOwnerId(ownerId: string, filters?: {
    status?: string;
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      let query = this.db('parking_spaces').where('owner_id', ownerId);

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const parking_spacesData = await query.orderBy('created_at', 'desc');
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding parking_spaces by owner ID:', error);
      throw error;
    }
  }

  async findByLocation(location: Location, radiusKm: number, filters?: {
    type?: string;
    priceMin?: number;
    priceMax?: number;
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      // Using Haversine formula for distance calculation
      const lat = location.getLatitude();
      const lng = location.getLongitude();
      
      let query = this.db('parking_spaces')
        .select('*')
        .select(
          this.db.raw(`
            (6371 * acos(
              cos(radians(?)) * 
              cos(radians(latitude)) * 
              cos(radians(longitude) - radians(?)) + 
              sin(radians(?)) * 
              sin(radians(latitude))
            )) AS distance
          `, [lat, lng, lat])
        )
        .whereRaw(`
          (6371 * acos(
            cos(radians(?)) * 
            cos(radians(latitude)) * 
            cos(radians(longitude) - radians(?)) + 
            sin(radians(?)) * 
            sin(radians(latitude))
          )) <= ?
        `, [lat, lng, lat, radiusKm])
        .orderByRaw(`
          (6371 * acos(
            cos(radians(?)) * 
            cos(radians(latitude)) * 
            cos(radians(longitude) - radians(?)) + 
            sin(radians(?)) * 
            sin(radians(latitude))
          ))
        `, [lat, lng, lat]);

      if (filters) {
        if (filters.type) {
          query = query.where('type', filters.type);
        }
        if (filters.priceMin !== undefined) {
          query = query.where('price_per_day', '>=', filters.priceMin);
        }
        if (filters.priceMax !== undefined) {
          query = query.where('price_per_day', '<=', filters.priceMax);
        }
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const parking_spacesData = await query;
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding parking_spaces by location:', error);
      throw error;
    }
  }

  async findByType(type: string, filters?: {
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      let query = this.db('parking_spaces').where('type', type);

      if (filters) {
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const parking_spacesData = await query.orderBy('created_at', 'desc');
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding parking_spaces by type:', error);
      throw error;
    }
  }

  async findByPriceRange(priceMin: Money, priceMax: Money, filters?: {
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      let query = this.db('parking_spaces')
        .where('price_per_day', '>=', priceMin.getAmount())
        .where('price_per_day', '<=', priceMax.getAmount())
        .where('currency', priceMin.getCurrency());

      if (filters) {
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const parking_spacesData = await query.orderBy('price_per_day', 'asc');
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding parking_spaces by price range:', error);
      throw error;
    }
  }

  async findAll(filters?: {
    status?: string;
    isAvailable?: boolean;
    type?: string;
    brand?: string;
    yearMin?: number;
    yearMax?: number;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      let query = this.db('parking_spaces');

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.type) {
          query = query.where('type', filters.type);
        }
        if (filters.brand) {
          query = query.where('brand', 'ilike', `%${filters.brand}%`);
        }
        if (filters.yearMin !== undefined) {
          query = query.where('year', '>=', filters.yearMin);
        }
        if (filters.yearMax !== undefined) {
          query = query.where('year', '<=', filters.yearMax);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const parking_spacesData = await query.orderBy('created_at', 'desc');
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding parking_spaces:', error);
      throw error;
    }
  }

  async save(motorcycle: ParkingSpace): Promise<ParkingSpace> {
    try {
      const motorcycleData = this.mapToDatabase(motorcycle);
      const [savedParkingSpace] = await this.db('parking_spaces').insert(motorcycleData).returning('*');
      return this.mapToEntity(savedParkingSpace);
    } catch (error) {
      logger.error('Error saving motorcycle:', error);
      throw error;
    }
  }

  async update(motorcycle: ParkingSpace): Promise<ParkingSpace> {
    try {
      const motorcycleData = this.mapToDatabase(motorcycle);
      const [updatedParkingSpace] = await this.db('parking_spaces')
        .where('id', motorcycle.id)
        .update({
          ...motorcycleData,
          updated_at: new Date(),
        })
        .returning('*');
      return this.mapToEntity(updatedParkingSpace);
    } catch (error) {
      logger.error('Error updating motorcycle:', error);
      throw error;
    }
  }

  async delete(id: string): Promise<void> {
    try {
      await this.db('parking_spaces').where('id', id).del();
    } catch (error) {
      logger.error('Error deleting motorcycle:', error);
      throw error;
    }
  }

  async exists(id: string): Promise<boolean> {
    try {
      const count = await this.db('parking_spaces').where('id', id).count('* as count').first();
      return parseInt(count?.count as string) > 0;
    } catch (error) {
      logger.error('Error checking motorcycle existence:', error);
      throw error;
    }
  }

  async count(filters?: {
    status?: string;
    isAvailable?: boolean;
    type?: string;
    brand?: string;
    yearMin?: number;
    yearMax?: number;
  }): Promise<number> {
    try {
      let query = this.db('parking_spaces');

      if (filters) {
        if (filters.status) {
          query = query.where('status', filters.status);
        }
        if (filters.isAvailable !== undefined) {
          query = query.where('is_available', filters.isAvailable);
        }
        if (filters.type) {
          query = query.where('type', filters.type);
        }
        if (filters.brand) {
          query = query.where('brand', 'ilike', `%${filters.brand}%`);
        }
        if (filters.yearMin !== undefined) {
          query = query.where('year', '>=', filters.yearMin);
        }
        if (filters.yearMax !== undefined) {
          query = query.where('year', '<=', filters.yearMax);
        }
      }

      const result = await query.count('* as count').first();
      return parseInt(result?.count as string);
    } catch (error) {
      logger.error('Error counting parking_spaces:', error);
      throw error;
    }
  }

  async findAvailableInDateRange(startDate: Date, endDate: Date, location?: Location, radiusKm?: number): Promise<ParkingSpace[]> {
    try {
      // Find parking_spaces that don't have conflicting bookings
      let query = this.db('parking_spaces')
        .where('is_available', true)
        .where('status', 'available')
        .whereNotExists(function() {
          this.select('*')
            .from('bookings')
            .whereRaw('bookings.motorcycle_id = parking_spaces.id')
            .where('status', 'in', ['confirmed', 'active'])
            .where(function() {
              this.whereBetween('start_date', [startDate, endDate])
                .orWhereBetween('end_date', [startDate, endDate])
                .orWhere(function() {
                  this.where('start_date', '<=', startDate)
                    .where('end_date', '>=', endDate);
                });
            });
        });

      if (location && radiusKm) {
        const lat = location.getLatitude();
        const lng = location.getLongitude();
        
        query = query
          .select('*')
          .select(
            this.db.raw(`
              (6371 * acos(
                cos(radians(?)) * 
                cos(radians(latitude)) * 
                cos(radians(longitude) - radians(?)) + 
                sin(radians(?)) * 
                sin(radians(latitude))
              )) AS distance
            `, [lat, lng, lat])
          )
          .whereRaw(`
            (6371 * acos(
              cos(radians(?)) * 
              cos(radians(latitude)) * 
              cos(radians(longitude) - radians(?)) + 
              sin(radians(?)) * 
              sin(radians(latitude))
            )) <= ?
          `, [lat, lng, lat, radiusKm])
          .orderByRaw(`
            (6371 * acos(
              cos(radians(?)) * 
              cos(radians(latitude)) * 
              cos(radians(longitude) - radians(?)) + 
              sin(radians(?)) * 
              sin(radians(latitude))
            ))
          `, [lat, lng, lat]);
      }

      const parking_spacesData = await query;
      return parking_spacesData.map(motorcycleData => this.mapToEntity(motorcycleData));
    } catch (error) {
      logger.error('Error finding available parking_spaces in date range:', error);
      throw error;
    }
  }

  private mapToEntity(parkingSpaceData: any): ParkingSpace {
    const parkingSpaceProps: ParkingSpaceProps = {
      id: parkingSpaceData.id,
      ownerId: parkingSpaceData.owner_id,
      title: parkingSpaceData.title,
      description: parkingSpaceData.description,
      type: parkingSpaceData.type,
      capacity: parkingSpaceData.capacity,
      dimensions: {
        length: parseFloat(parkingSpaceData.length),
        width: parseFloat(parkingSpaceData.width),
        height: parkingSpaceData.height ? parseFloat(parkingSpaceData.height) : undefined,
      },
      pricePerHour: parseFloat(parkingSpaceData.price_per_hour),
      pricePerDay: parseFloat(parkingSpaceData.price_per_day),
      pricePerWeek: parseFloat(parkingSpaceData.price_per_week),
      pricePerMonth: parseFloat(parkingSpaceData.price_per_month),
      currency: parkingSpaceData.currency,
      features: this.parseJsonArray(parkingSpaceData.features),
      images: this.parseJsonArray(parkingSpaceData.images),
      location: {
        latitude: parseFloat(parkingSpaceData.latitude),
        longitude: parseFloat(parkingSpaceData.longitude),
        address: parkingSpaceData.address,
        city: parkingSpaceData.city,
        country: parkingSpaceData.country,
        district: parkingSpaceData.district,
      },
      status: parkingSpaceData.status,
      isAvailable: parkingSpaceData.is_available,
      rules: parkingSpaceData.rules,
      accessInstructions: parkingSpaceData.access_instructions,
      createdAt: parkingSpaceData.created_at,
      updatedAt: parkingSpaceData.updated_at,
    };

    return new ParkingSpace(parkingSpaceProps);
  }

  private mapToDatabase(parkingSpace: ParkingSpace): any {
    return {
      id: parkingSpace.id,
      owner_id: parkingSpace.ownerId,
      title: parkingSpace.title,
      description: parkingSpace.description,
      type: parkingSpace.type,
      capacity: parkingSpace.capacity,
      length: parkingSpace.dimensions.length,
      width: parkingSpace.dimensions.width,
      height: parkingSpace.dimensions.height,
      price_per_hour: parkingSpace.pricePerHour.getAmount(),
      price_per_day: parkingSpace.pricePerDay.getAmount(),
      price_per_week: parkingSpace.pricePerWeek.getAmount(),
      price_per_month: parkingSpace.pricePerMonth.getAmount(),
      currency: parkingSpace.pricePerHour.getCurrency(),
      features: JSON.stringify(Array.isArray(parkingSpace.features) ? parkingSpace.features : []),
      images: JSON.stringify(Array.isArray(parkingSpace.images) ? parkingSpace.images : []),
      latitude: parkingSpace.location.getLatitude(),
      longitude: parkingSpace.location.getLongitude(),
      address: parkingSpace.location.getAddress(),
      city: parkingSpace.location.getCity(),
      country: parkingSpace.location.getCountry(),
      district: parkingSpace.location.getDistrict(),
      status: parkingSpace.status,
      is_available: parkingSpace.isAvailable,
      rules: parkingSpace.rules,
      access_instructions: parkingSpace.accessInstructions,
      created_at: parkingSpace.createdAt,
      updated_at: parkingSpace.updatedAt,
    };
  }

  private parseJsonArray(value: any): string[] {
    if (!value) return [];
    if (Array.isArray(value)) return value;
    if (typeof value === 'string') {
      try {
        const parsed = JSON.parse(value);
        return Array.isArray(parsed) ? parsed : [];
      } catch (error) {
        logger.warn('Failed to parse JSON array:', value);
        return [];
      }
    }
    return [];
  }
}
