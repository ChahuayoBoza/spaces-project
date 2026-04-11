import { Request, Response, NextFunction } from 'express';
import { ParkingSpaceService } from '../../application/services/ParkingSpaceService';
import { UserRepository } from '../../infrastructure/repositories/UserRepository';
import { OwnerPropertyVerificationRepository } from '../../infrastructure/repositories/OwnerPropertyVerificationRepository';
import { ParkingSpaceRepository } from '../../infrastructure/repositories/ParkingSpaceRepository';
import { Location } from '../../domain/value-objects/Location';
import { ResponseHelper } from '../../shared/utils/response';
import { validate, commonSchemas } from '../../shared/utils/validation';
import { GeocodingService } from '../../application/services/GeocodingService';
import Joi from 'joi';
import logger from '../../shared/utils/logger';

export class ParkingSpaceController {
  private readonly parkingSpaceService: ParkingSpaceService;
  private readonly geocodingService: GeocodingService;

  constructor() {
    const userRepository = new UserRepository();
    const parkingSpaceRepository = new ParkingSpaceRepository();
    const ownerVerificationRepository = new OwnerPropertyVerificationRepository();
    this.parkingSpaceService = new ParkingSpaceService(
      parkingSpaceRepository,
      userRepository,
      ownerVerificationRepository
    );
    this.geocodingService = new GeocodingService();
  }

  // Validation schemas
  private readonly createParkingSpaceSchema = Joi.object({
    title: Joi.string().min(2).max(100).required(),
    description: Joi.string().max(1000).optional(),
    type: Joi.string().valid('garage', 'covered', 'outdoor', 'secure', 'street', 'private').required(),
    capacity: Joi.number().integer().min(1).max(10).required(),
    dimensions: Joi.object({
      length: Joi.number().positive().max(20).required(),
      width: Joi.number().positive().max(20).required(),
      height: Joi.number().positive().max(10).optional(),
    }).required(),
    pricePerHour: Joi.number().positive().max(100).required(),
    pricePerDay: Joi.number().positive().max(1000).required(),
    pricePerWeek: Joi.number().positive().max(5000).required(),
    pricePerMonth: Joi.number().positive().max(20000).required(),
    currency: Joi.string().valid('USD', 'EUR', 'GBP', 'CAD', 'AUD', 'PEN', 'MXN', 'ARS', 'COP', 'CLP', 'BRL').default('USD'),
    features: Joi.array().items(Joi.string()).default([]),
    images: Joi.array().items(Joi.string().uri()).default([]),
    location: commonSchemas.location.required(),
    district: Joi.string().min(2).max(100).optional(),
    rules: Joi.string().max(500).optional(),
    accessInstructions: Joi.string().max(500).optional(),
  });

  private readonly updateParkingSpaceSchema = Joi.object({
    title: Joi.string().min(5).max(100).optional(),
    description: Joi.string().max(1000).optional().allow(''),
    type: Joi.string().valid('garage', 'covered', 'outdoor', 'secure', 'street', 'private').optional(),
    capacity: Joi.number().integer().min(1).max(10).optional(),
    dimensions: Joi.object({
      length: Joi.number().positive().max(20).required(),
      width: Joi.number().positive().max(20).required(),
      height: Joi.number().positive().max(10).optional(),
    }).optional(),
    pricePerHour: Joi.number().positive().max(100).optional(),
    pricePerDay: Joi.number().positive().max(1000).optional(),
    pricePerWeek: Joi.number().positive().max(5000).optional(),
    pricePerMonth: Joi.number().positive().max(20000).optional(),
    currency: Joi.string().valid('USD', 'EUR', 'GBP', 'CAD', 'AUD', 'PEN', 'MXN', 'ARS', 'COP', 'CLP', 'BRL').optional(),
    features: Joi.array().items(Joi.string()).optional(),
    images: Joi.array().items(Joi.string().uri()).optional(),
    location: commonSchemas.location.optional(),
    district: Joi.string().min(2).max(100).optional(),
    rules: Joi.string().max(500).optional().allow(''),
    accessInstructions: Joi.string().max(500).optional().allow(''),
    status: Joi.string().valid('available', 'occupied', 'maintenance', 'unavailable').optional(),
  });

  private readonly searchParkingSpaceSchema = Joi.object({
    location: Joi.object({
      latitude: Joi.number().min(-90).max(90).required(),
      longitude: Joi.number().min(-180).max(180).required(),
      radiusKm: Joi.number().positive().max(500).default(50),
    }).optional(),
    type: Joi.string().valid('garage', 'covered', 'outdoor', 'secure', 'street', 'private').optional(),
    priceMin: Joi.number().positive().optional(),
    priceMax: Joi.number().positive().optional(),
    features: Joi.array().items(Joi.string()).optional(),
    limit: commonSchemas.pagination.limit,
    offset: Joi.number().integer().min(0).default(0),
  });

  private readonly searchByAddressSchema = Joi.object({
    address: Joi.string().min(3).max(200).required(),
    radiusKm: Joi.number().positive().max(500).default(5),
    type: Joi.string().valid('garage', 'covered', 'outdoor', 'secure', 'street', 'private').optional(),
    priceMin: Joi.number().positive().optional(),
    priceMax: Joi.number().positive().optional(),
    features: Joi.array().items(Joi.string()).optional(),
    limit: commonSchemas.pagination.limit,
    offset: Joi.number().integer().min(0).default(0),
  });

  private readonly dateRangeParkingSpaceSchema = Joi.object({
    startDate: Joi.date().iso().required(),
    endDate: Joi.date().iso().greater(Joi.ref('startDate')).required(),
    location: Joi.object({
      latitude: Joi.number().min(-90).max(90).required(),
      longitude: Joi.number().min(-180).max(180).required(),
      radiusKm: Joi.number().positive().max(500).default(50),
    }).optional(),
  });

  // Controller methods
  public createParkingSpace = [
    validate(this.createParkingSpaceSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const userId = (req as any).user.userId;
        let parkingSpaceData = {
          ...req.body,
          ownerId: userId,
        };

        // Validar que se proporcione al menos dirección o coordenadas
        const hasCoordinates = parkingSpaceData.location.latitude && parkingSpaceData.location.longitude;
        const hasAddress = parkingSpaceData.location.address || parkingSpaceData.district || parkingSpaceData.location.city;
        
        if (!hasCoordinates && !hasAddress) {
          throw new Error('Se requiere al menos coordenadas (latitude, longitude) o información de dirección (address, district, city).');
        }

        // Si no hay coordenadas, usar geocoding como fallback
        if (!hasCoordinates) {
          const { location, district } = parkingSpaceData;
          
          // Construir dirección completa para geocoding
          const fullAddress = [
            location.address,
            district,
            location.city,
            location.country
          ].filter(Boolean).join(', ');

          if (fullAddress) {
            const geocodingResult = await this.geocodingService.geocodeAddress(fullAddress);
            
            if (geocodingResult) {
              // Actualizar coordenadas con geocoding
              parkingSpaceData.location.latitude = geocodingResult.latitude;
              parkingSpaceData.location.longitude = geocodingResult.longitude;
              
              // Actualizar dirección con la encontrada por geocoding
              parkingSpaceData.location.address = geocodingResult.address;
              parkingSpaceData.location.city = geocodingResult.city;
              parkingSpaceData.location.country = geocodingResult.country;
              
              logger.info('Geocoding fallback applied:', {
                originalAddress: fullAddress,
                foundAddress: geocodingResult.address,
                coordinates: { lat: geocodingResult.latitude, lng: geocodingResult.longitude }
              });
            } else {
              throw new Error('No se pudo encontrar la ubicación. Por favor, verifica la dirección o proporciona coordenadas.');
            }
          } else {
            throw new Error('Se requiere información de dirección para usar geocoding automático.');
          }
        }

        // Validar que las coordenadas sean válidas
        if (!parkingSpaceData.location.latitude || !parkingSpaceData.location.longitude) {
          throw new Error('Se requieren coordenadas válidas (latitude y longitude) o una dirección completa.');
        }
        
        const parkingSpace = await this.parkingSpaceService.createParkingSpace(parkingSpaceData);
        
        ResponseHelper.created(res, parkingSpace.toJSON(), 'Parking space created successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public getParkingSpace = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const motorcycle = await this.parkingSpaceService.getParkingSpaceById(id);
      
      ResponseHelper.success(res, motorcycle.toJSON(), 'Motorcycle retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public updateParkingSpace = [
    validate(this.updateParkingSpaceSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { id } = req.params;
        const userId = (req as any).user.userId;
        
        const motorcycle = await this.parkingSpaceService.updateParkingSpace(id, req.body, userId);
        
        ResponseHelper.success(res, motorcycle.toJSON(), 'Motorcycle updated successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public deleteParkingSpace = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { id } = req.params;
      const userId = (req as any).user.userId;
      
      await this.parkingSpaceService.deleteParkingSpace(id, userId);
      
      ResponseHelper.noContent(res, 'Motorcycle deleted successfully');
    } catch (error) {
      next(error);
    }
  };

  public getMyParkingSpaces = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user.userId;
      const { status, isAvailable, limit, offset } = req.query;
      
      const motorcycles = await this.parkingSpaceService.getParkingSpacesByOwner(userId, {
        status: status as string,
        isAvailable: isAvailable ? isAvailable === 'true' : undefined,
        limit: limit ? Number.parseInt(limit as string) : undefined,
        offset: offset ? Number.parseInt(offset as string) : undefined,
      });
      
      ResponseHelper.success(res, motorcycles.map(m => m.toJSON()), 'Motorcycles retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public searchParkingSpaces = [
    validate(this.searchParkingSpaceSchema, 'query'),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const motorcycles = await this.parkingSpaceService.searchParkingSpaces(req.query as any);
        
        ResponseHelper.success(res, motorcycles.map(m => m.toJSON()), 'Search completed successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public searchParkingSpacesByAddress = [
    validate(this.searchByAddressSchema, 'query'),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { address, radiusKm, ...otherFilters } = req.query as any;
        
        // Get user's IP for country detection
        const userIP = req.ip || req.socket.remoteAddress;
        
        // Geocode the address to get coordinates
        const geocodingResult = await this.geocodingService.geocodeAddress(address, userIP);
        
        if (!geocodingResult) {
          ResponseHelper.badRequest(res, 'Could not find the specified address. Please try a different address.');
          return;
        }

        // Create location object from geocoding result (for potential future use)
        this.geocodingService.createLocationFromGeocoding(geocodingResult);
        
        // Search with coordinates
        const searchParams = {
          location: {
            latitude: geocodingResult.latitude,
            longitude: geocodingResult.longitude,
            radiusKm: radiusKm || 5,
          },
          ...otherFilters,
        };

        const parkingSpaces = await this.parkingSpaceService.searchParkingSpaces(searchParams);
        
        // Add geocoding info to response
        const response = {
          geocoding: {
            originalAddress: address,
            foundAddress: geocodingResult.address,
            coordinates: {
              latitude: geocodingResult.latitude,
              longitude: geocodingResult.longitude,
            },
            city: geocodingResult.city,
            country: geocodingResult.country,
            userIP: userIP,
            countryDetection: userIP ? 'enabled' : 'disabled',
          },
          results: parkingSpaces.map(p => p.toJSON()),
        };
        
        ResponseHelper.success(res, response, 'Search by address completed successfully');
      } catch (error) {
        logger.error('Search by address error:', error);
        next(error);
      }
    },
  ];

  public getAvailableParkingSpaces = [
    validate(this.dateRangeParkingSpaceSchema, 'query'),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { startDate, endDate, location } = req.query;
        
        let locationObj;
        if (location) {
          const loc = location as any;
          locationObj = new Location(
            loc.latitude,
            loc.longitude
          );
        }
        
        const parkingSpaces = await this.parkingSpaceService.getAvailableParkingSpacesInDateRange(
          new Date(startDate as string),
          new Date(endDate as string),
          locationObj
        );
        
        ResponseHelper.success(res, parkingSpaces.map(p => p.toJSON()), 'Available parking spaces retrieved successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public getParkingSpaceTypes = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const types = await this.parkingSpaceService.getParkingSpaceTypes();
      
      ResponseHelper.success(res, types, 'Motorcycle types retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public getParkingSpaceStatuses = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const statuses = await this.parkingSpaceService.getParkingSpaceStatuses();
      
      ResponseHelper.success(res, statuses, 'Motorcycle statuses retrieved successfully');
    } catch (error) {
      next(error);
    }
  };

  public getParkingSpaceStats = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user?.userId; // Optional for admin access
      const stats = await this.parkingSpaceService.getParkingSpaceStats(userId);
      
      ResponseHelper.success(res, stats, 'Motorcycle statistics retrieved successfully');
    } catch (error) {
      next(error);
    }
  };
}
