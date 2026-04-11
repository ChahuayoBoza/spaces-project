import { Response, NextFunction } from 'express';
import Joi from 'joi';

import { OwnerPropertyVerificationService } from '../../application/services/OwnerPropertyVerificationService';
import { OwnerPropertyVerificationRepository } from '../../infrastructure/repositories/OwnerPropertyVerificationRepository';
import { ResponseHelper } from '../../shared/utils/response';
import { validate } from '../../shared/utils/validation';
import { RequestWithUser } from '../../shared/types';

export class OwnerPropertyVerificationController {
  private readonly service: OwnerPropertyVerificationService;

  private readonly upsertSchema = Joi.object({
    dniNumber: Joi.string().trim().min(8).max(16).required(),
    dniFrontImageUrl: Joi.string().trim().min(12).max(2048).required(),
    dniBackImageUrl: Joi.string().trim().min(12).max(2048).required(),
    utilityBillImageUrls: Joi.array()
      .items(Joi.string().trim().min(12).max(2048))
      .min(2)
      .max(10)
      .required()
      .messages({
        'array.min': 'Se requiere al menos un recibo de luz y uno de agua (mínimo 2 imágenes)',
      }),
  });

  constructor() {
    this.service = new OwnerPropertyVerificationService(new OwnerPropertyVerificationRepository());
  }

  getMine = async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = req.user!.userId;
      const data = await this.service.getMine(userId);
      ResponseHelper.success(res, data, data ? undefined : 'Sin envío de documentos aún');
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
          dniNumber: string;
          dniFrontImageUrl: string;
          dniBackImageUrl: string;
          utilityBillImageUrls: string[];
        };
        const saved = await this.service.submit(userId, body);
        ResponseHelper.success(res, saved, 'Documentación guardada; estado: pendiente de revisión');
      } catch (error) {
        next(error);
      }
    },
  ];
}
