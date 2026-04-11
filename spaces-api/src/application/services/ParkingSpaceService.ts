import { ParkingSpace } from '../../domain/entities/ParkingSpace';
import { Location } from '../../domain/value-objects/Location';
import { Money } from '../../domain/value-objects/Money';
import { IParkingSpaceRepository } from '../../domain/repositories/IParkingSpaceRepository';
import { IUserRepository } from '../../domain/repositories/IUserRepository';
import { OwnerPropertyVerificationRepository } from '../../infrastructure/repositories/OwnerPropertyVerificationRepository';
import { NotFoundError, AuthorizationError, BusinessLogicError } from '../../shared/errors';
import { OWNER_VERIFICATION_STATUS, PARKING_SPACE_STATUS, PARKING_SPACE_TYPES } from '../../shared/constants';
import logger from '../../shared/utils/logger';

export interface CreateParkingSpaceData {
  ownerId: string;
  title: string;
  description?: string;
  type: string;
  capacity: number;
  dimensions: {
    length: number;
    width: number;
    height?: number;
  };
  pricePerHour: number;
  pricePerDay: number;
  pricePerWeek: number;
  pricePerMonth: number;
  currency?: string;
  features?: string[];
  images?: string[];
  location: {
    latitude: number;
    longitude: number;
    address?: string;
    city?: string;
    country?: string;
  };
  rules?: string;
  accessInstructions?: string;
}

export interface UpdateParkingSpaceData {
  title?: string;
  description?: string;
  type?: string;
  capacity?: number;
  dimensions?: {
    length: number;
    width: number;
    height?: number;
  };
  pricePerHour?: number;
  pricePerDay?: number;
  pricePerWeek?: number;
  pricePerMonth?: number;
  currency?: string;
  features?: string[];
  images?: string[];
  location?: {
    latitude: number;
    longitude: number;
    address?: string;
    city?: string;
    country?: string;
    district?: string;
  };
  district?: string;
  rules?: string;
  accessInstructions?: string;
  status?: string;
}

export interface SearchFilters {
  location?: {
    latitude: number;
    longitude: number;
    radiusKm?: number;
  };
  type?: string;
  priceMin?: number;
  priceMax?: number;
  brand?: string;
  yearMin?: number;
  yearMax?: number;
  features?: string[];
  limit?: number;
  offset?: number;
}

export class ParkingSpaceService {
  constructor(
    private parkingSpaceRepository: IParkingSpaceRepository,
    private userRepository: IUserRepository,
    private ownerVerificationRepository: OwnerPropertyVerificationRepository
  ) {}

  async createParkingSpace(data: CreateParkingSpaceData): Promise<ParkingSpace> {
    try {
      // Verify owner exists and has permission
      const owner = await this.userRepository.findById(data.ownerId);
      if (!owner) {
        throw new NotFoundError('Owner not found');
      }

      if (!owner.canManageParkingSpaces()) {
        throw new AuthorizationError('User does not have permission to create motorcycles');
      }

      if (owner.isSpaceOwner() && !owner.isAdmin()) {
        const verification = await this.ownerVerificationRepository.findByUserId(data.ownerId);
        if (!verification || verification.status !== OWNER_VERIFICATION_STATUS.APPROVED) {
          throw new BusinessLogicError(
            'Completa la verificación de titularidad (DNI y recibos de luz y agua) y espera la aprobación antes de publicar un espacio.'
          );
        }
      }

      // Create parking space entity
      const parkingSpace = new ParkingSpace({
        ownerId: data.ownerId,
        title: data.title,
        description: data.description,
        type: data.type,
        capacity: data.capacity,
        dimensions: data.dimensions,
        pricePerHour: data.pricePerHour,
        pricePerDay: data.pricePerDay,
        pricePerWeek: data.pricePerWeek,
        pricePerMonth: data.pricePerMonth,
        currency: data.currency || 'USD',
        features: data.features || [],
        images: data.images || [],
        location: data.location,
        rules: data.rules,
        accessInstructions: data.accessInstructions,
        status: PARKING_SPACE_STATUS.AVAILABLE,
        isAvailable: true,
      });

      // Save to database
      const savedParkingSpace = await this.parkingSpaceRepository.save(parkingSpace);

      logger.info(`ParkingSpace created successfully: ${savedParkingSpace.id}`);

      return savedParkingSpace;
    } catch (error) {
      logger.error('Error creating motorcycle:', error);
      throw error;
    }
  }

  async getParkingSpaceById(id: string): Promise<ParkingSpace> {
    try {
      const motorcycle = await this.parkingSpaceRepository.findById(id);
      if (!motorcycle) {
        throw new NotFoundError('ParkingSpace not found');
      }

      return motorcycle;
    } catch (error) {
      logger.error('Error getting motorcycle by ID:', error);
      throw error;
    }
  }

  async updateParkingSpace(id: string, data: UpdateParkingSpaceData, userId: string): Promise<ParkingSpace> {
    try {
      const parkingSpace = await this.parkingSpaceRepository.findById(id);
      if (!parkingSpace) {
        throw new NotFoundError('ParkingSpace not found');
      }

      const user = await this.userRepository.findById(userId);
      if (!user) {
        throw new NotFoundError('User not found');
      }

      if (parkingSpace.ownerId !== userId && !user.isAdmin()) {
        throw new AuthorizationError('You can only update your own parking spaces');
      }

      if (data.title !== undefined) {
        parkingSpace.updateTitle(data.title);
      }
      if (data.description !== undefined) {
        parkingSpace.updateDescription(data.description);
      }
      if (data.type !== undefined) {
        parkingSpace.updateType(data.type);
      }
      if (data.capacity !== undefined) {
        parkingSpace.updateCapacity(data.capacity);
      }
      if (data.dimensions !== undefined) {
        parkingSpace.updateDimensions(data.dimensions);
      }

      const hasPricing =
        data.pricePerHour !== undefined ||
        data.pricePerDay !== undefined ||
        data.pricePerWeek !== undefined ||
        data.pricePerMonth !== undefined ||
        data.currency !== undefined;
      if (hasPricing) {
        parkingSpace.updatePricing({
          pricePerHour: data.pricePerHour,
          pricePerDay: data.pricePerDay,
          pricePerWeek: data.pricePerWeek,
          pricePerMonth: data.pricePerMonth,
          currency: data.currency,
        });
      }

      if (data.location !== undefined) {
        const loc = data.location;
        parkingSpace.replaceLocation({
          latitude: loc.latitude,
          longitude: loc.longitude,
          address: loc.address,
          city: loc.city,
          country: loc.country,
          district: data.district ?? loc.district,
        });
      } else if (data.district !== undefined) {
        const loc = parkingSpace.location;
        parkingSpace.replaceLocation({
          latitude: loc.getLatitude(),
          longitude: loc.getLongitude(),
          address: loc.getAddress(),
          city: loc.getCity(),
          country: loc.getCountry(),
          district: data.district,
        });
      }

      if (data.features !== undefined) {
        parkingSpace.setFeatures(data.features);
      }
      if (data.images !== undefined) {
        parkingSpace.setImages(data.images);
      }
      if (data.rules !== undefined) {
        parkingSpace.updateRules(data.rules);
      }
      if (data.accessInstructions !== undefined) {
        parkingSpace.updateAccessInstructions(data.accessInstructions);
      }
      if (data.status !== undefined) {
        parkingSpace.setStatus(data.status);
      }

      const updatedParkingSpace = await this.parkingSpaceRepository.update(parkingSpace);

      logger.info(`ParkingSpace updated successfully: ${updatedParkingSpace.id}`);

      return updatedParkingSpace;
    } catch (error) {
      logger.error('Error updating parking space:', error);
      throw error;
    }
  }

  async deleteParkingSpace(id: string, userId: string): Promise<void> {
    try {
      const motorcycle = await this.parkingSpaceRepository.findById(id);
      if (!motorcycle) {
        throw new NotFoundError('ParkingSpace not found');
      }

      // Check if user has permission to delete
      const user = await this.userRepository.findById(userId);
      if (!user) {
        throw new NotFoundError('User not found');
      }

      if (motorcycle.ownerId !== userId && !user.isAdmin()) {
        throw new AuthorizationError('You can only delete your own motorcycles');
      }

      // Check if motorcycle has active bookings
      // TODO: Implement booking check when BookingRepository is ready
      
      await this.parkingSpaceRepository.delete(id);

      logger.info(`ParkingSpace deleted successfully: ${id}`);
    } catch (error) {
      logger.error('Error deleting motorcycle:', error);
      throw error;
    }
  }

  async getParkingSpacesByOwner(ownerId: string, filters?: {
    status?: string;
    isAvailable?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<ParkingSpace[]> {
    try {
      return await this.parkingSpaceRepository.findByOwnerId(ownerId, filters);
    } catch (error) {
      logger.error('Error getting motorcycles by owner:', error);
      throw error;
    }
  }

  async searchParkingSpaces(filters: SearchFilters): Promise<ParkingSpace[]> {
    try {
      if (filters.location) {
        const location = new Location(
          filters.location.latitude,
          filters.location.longitude
        );
        
        return await this.parkingSpaceRepository.findByLocation(
          location,
          filters.location.radiusKm || 50, // Default 50km radius
          {
            type: filters.type,
            priceMin: filters.priceMin,
            priceMax: filters.priceMax,
            isAvailable: true,
            limit: filters.limit,
            offset: filters.offset,
          }
        );
      }

      if (filters.type) {
        return await this.parkingSpaceRepository.findByType(filters.type, {
          isAvailable: true,
          limit: filters.limit,
          offset: filters.offset,
        });
      }

      if (filters.priceMin !== undefined && filters.priceMax !== undefined) {
        const priceMin = new Money(filters.priceMin, 'USD');
        const priceMax = new Money(filters.priceMax, 'USD');
        
        return await this.parkingSpaceRepository.findByPriceRange(priceMin, priceMax, {
          isAvailable: true,
          limit: filters.limit,
          offset: filters.offset,
        });
      }

      // General search
      return await this.parkingSpaceRepository.findAll({
        isAvailable: true,
        type: filters.type,
        brand: filters.brand,
        yearMin: filters.yearMin,
        yearMax: filters.yearMax,
        limit: filters.limit,
        offset: filters.offset,
      });
    } catch (error) {
      logger.error('Error searching motorcycles:', error);
      throw error;
    }
  }

  async getAvailableParkingSpacesInDateRange(
    startDate: Date,
    endDate: Date,
    location?: Location,
    radiusKm?: number
  ): Promise<ParkingSpace[]> {
    try {
      if (startDate >= endDate) {
        throw new BusinessLogicError('Start date must be before end date');
      }

      return await this.parkingSpaceRepository.findAvailableInDateRange(
        startDate,
        endDate,
        location,
        radiusKm
      );
    } catch (error) {
      logger.error('Error getting available motorcycles in date range:', error);
      throw error;
    }
  }

  async getParkingSpaceTypes(): Promise<string[]> {
    return Object.values(PARKING_SPACE_TYPES);
  }

  async getParkingSpaceStatuses(): Promise<string[]> {
    return Object.values(PARKING_SPACE_STATUS);
  }

  async getParkingSpaceStats(ownerId?: string): Promise<{
    total: number;
    available: number;
    rented: number;
    maintenance: number;
    unavailable: number;
  }> {
    try {
      // Note: ownerId filter is not supported in the current repository interface
      // This would need to be added to the repository interface
      
      const [
        total,
        available,
        rented,
        maintenance,
        unavailable,
      ] = await Promise.all([
        this.parkingSpaceRepository.count(),
        this.parkingSpaceRepository.count({ status: PARKING_SPACE_STATUS.AVAILABLE }),
        this.parkingSpaceRepository.count({ status: PARKING_SPACE_STATUS.OCCUPIED }),
        this.parkingSpaceRepository.count({ status: PARKING_SPACE_STATUS.MAINTENANCE }),
        this.parkingSpaceRepository.count({ status: PARKING_SPACE_STATUS.UNAVAILABLE }),
      ]);

      return {
        total,
        available,
        rented,
        maintenance,
        unavailable,
      };
    } catch (error) {
      logger.error('Error getting motorcycle stats:', error);
      throw error;
    }
  }
}
