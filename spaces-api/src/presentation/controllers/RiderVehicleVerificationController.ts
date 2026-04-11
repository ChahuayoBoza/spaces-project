import { Response, NextFunction } from 'express';
import Joi from 'joi';

import { RiderVehicleVerificationService } from '../../application/services/RiderVehicleVerificationService';
import { RiderVehicleVerificationRepository } from '../../infrastructure/repositories/RiderVehicleVerificationRepository';
import { ResponseHelper } from '../../shared/utils/response';
import { validate } from '../../shared/utils/validation';
import { RequestWithUser } from '../../shared/types';

export class RiderVehicleVerificationController {
  private readonly service: RiderVehicleVerificationService;

  private readonly upsertSchema = Joi.object({
    ownershipCardImageUrl: Joi.string().trim().min(12).max(2048).required(),
    motorcycleBrand: Joi.string().trim().min(2).max(80).required(),
    motorcycleModel: Joi.string().trim().min(1).max(80).required(),
    motorcycleYear: Joi.number().integer().min(1980).max(new Date().getFullYear() + 1).required(),
    licensePlate: Joi.string().trim().min(2).max(24).required(),
    motorcycleColor: Joi.string().trim().min(2).max(40).required(),
  });

  constructor() {
    this.service = new RiderVehicleVerificationService(new RiderVehicleVerificationRepository());
  }

  getMine = async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = req.user!.userId;
      const data = await this.service.getMine(userId);
      ResponseHelper.success(res, data, data ? undefined : 'Sin verificación de moto aún');
    } catch (error) {
      next(error);
    }
  };

  upsertMine = [
    validate(this.upsertSchema),
    async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
      try {
        const userId = req.user!.userId;
        const body = req.body as {
          ownershipCardImageUrl: string;
          motorcycleBrand: string;
          motorcycleModel: string;
          motorcycleYear: number;
          licensePlate: string;
          motorcycleColor: string;
        };
        const saved = await this.service.submit(userId, body);
        ResponseHelper.success(res, saved, 'Datos guardados; pendiente de revisión');
      } catch (error) {
        next(error);
      }
    },
  ];
}
