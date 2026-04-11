import { Knex } from 'knex';
import { v4 as uuidv4 } from 'uuid';

import DatabaseConnection from '../database/connection';
import { RIDER_VEHICLE_VERIFICATION_STATUS } from '../../shared/constants';
import logger from '../../shared/utils/logger';

export interface RiderVehicleVerificationRow {
  id: string;
  user_id: string;
  ownership_card_image_url: string;
  motorcycle_brand: string;
  motorcycle_model: string;
  motorcycle_year: number;
  license_plate: string;
  motorcycle_color: string;
  status: string;
  admin_notes: string | null;
  created_at: Date;
  updated_at: Date;
}

export interface RiderVehicleVerificationPublic {
  id: string;
  userId: string;
  ownershipCardImageUrl: string;
  motorcycleBrand: string;
  motorcycleModel: string;
  motorcycleYear: number;
  licensePlate: string;
  motorcycleColor: string;
  status: string;
  adminNotes: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface UpsertRiderVehicleVerificationInput {
  ownershipCardImageUrl: string;
  motorcycleBrand: string;
  motorcycleModel: string;
  motorcycleYear: number;
  licensePlate: string;
  motorcycleColor: string;
}

function toPublic(row: RiderVehicleVerificationRow): RiderVehicleVerificationPublic {
  return {
    id: row.id,
    userId: row.user_id,
    ownershipCardImageUrl: row.ownership_card_image_url,
    motorcycleBrand: row.motorcycle_brand,
    motorcycleModel: row.motorcycle_model,
    motorcycleYear: row.motorcycle_year,
    licensePlate: row.license_plate,
    motorcycleColor: row.motorcycle_color,
    status: row.status,
    adminNotes: row.admin_notes,
    createdAt: row.created_at.toISOString(),
    updatedAt: row.updated_at.toISOString(),
  };
}

export class RiderVehicleVerificationRepository {
  private readonly db: Knex;

  constructor() {
    this.db = DatabaseConnection.getInstance();
  }

  async findByUserId(userId: string): Promise<RiderVehicleVerificationPublic | null> {
    try {
      const row = await this.db<RiderVehicleVerificationRow>('rider_vehicle_verifications')
        .where('user_id', userId)
        .first();
      return row ? toPublic(row) : null;
    } catch (error) {
      logger.error('Error findByUserId rider vehicle verification:', error);
      throw error;
    }
  }

  async upsert(userId: string, input: UpsertRiderVehicleVerificationInput): Promise<RiderVehicleVerificationPublic> {
    try {
      const payload = {
        id: uuidv4(),
        user_id: userId,
        ownership_card_image_url: input.ownershipCardImageUrl.trim(),
        motorcycle_brand: input.motorcycleBrand.trim(),
        motorcycle_model: input.motorcycleModel.trim(),
        motorcycle_year: input.motorcycleYear,
        license_plate: input.licensePlate.trim().toUpperCase(),
        motorcycle_color: input.motorcycleColor.trim(),
        status: RIDER_VEHICLE_VERIFICATION_STATUS.PENDING,
        admin_notes: null,
        updated_at: this.db.fn.now(),
      };

      await this.db('rider_vehicle_verifications')
        .insert({
          ...payload,
          created_at: this.db.fn.now(),
        })
        .onConflict('user_id')
        .merge({
          ownership_card_image_url: payload.ownership_card_image_url,
          motorcycle_brand: payload.motorcycle_brand,
          motorcycle_model: payload.motorcycle_model,
          motorcycle_year: payload.motorcycle_year,
          license_plate: payload.license_plate,
          motorcycle_color: payload.motorcycle_color,
          status: RIDER_VEHICLE_VERIFICATION_STATUS.PENDING,
          admin_notes: null,
          updated_at: this.db.fn.now(),
        });

      const row = await this.db<RiderVehicleVerificationRow>('rider_vehicle_verifications')
        .where('user_id', userId)
        .first();
      if (!row) {
        throw new Error('Rider vehicle verification upsert failed');
      }
      return toPublic(row);
    } catch (error) {
      logger.error('Error upsert rider vehicle verification:', error);
      throw error;
    }
  }
}
