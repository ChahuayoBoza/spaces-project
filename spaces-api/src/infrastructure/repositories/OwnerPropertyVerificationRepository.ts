import { Knex } from 'knex';
import { v4 as uuidv4 } from 'uuid';

import DatabaseConnection from '../database/connection';
import { OWNER_VERIFICATION_STATUS } from '../../shared/constants';
import logger from '../../shared/utils/logger';

export interface OwnerPropertyVerificationRow {
  id: string;
  user_id: string;
  dni_number: string;
  dni_front_image_url: string;
  dni_back_image_url: string;
  utility_bill_image_urls: string[] | string;
  status: string;
  admin_notes: string | null;
  created_at: Date;
  updated_at: Date;
}

export interface OwnerPropertyVerificationPublic {
  id: string;
  userId: string;
  dniNumber: string;
  dniFrontImageUrl: string;
  dniBackImageUrl: string;
  utilityBillImageUrls: string[];
  status: string;
  adminNotes: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface UpsertOwnerVerificationInput {
  dniNumber: string;
  dniFrontImageUrl: string;
  dniBackImageUrl: string;
  utilityBillImageUrls: string[];
}

function parseUrls(raw: string[] | string): string[] {
  if (Array.isArray(raw)) {
    return raw;
  }
  try {
    const p = JSON.parse(raw as string);
    return Array.isArray(p) ? p.map(String) : [];
  } catch {
    return [];
  }
}

function toPublic(row: OwnerPropertyVerificationRow): OwnerPropertyVerificationPublic {
  return {
    id: row.id,
    userId: row.user_id,
    dniNumber: row.dni_number,
    dniFrontImageUrl: row.dni_front_image_url,
    dniBackImageUrl: row.dni_back_image_url,
    utilityBillImageUrls: parseUrls(row.utility_bill_image_urls),
    status: row.status,
    adminNotes: row.admin_notes,
    createdAt: row.created_at.toISOString(),
    updatedAt: row.updated_at.toISOString(),
  };
}

export class OwnerPropertyVerificationRepository {
  private readonly db: Knex;

  constructor() {
    this.db = DatabaseConnection.getInstance();
  }

  async findByUserId(userId: string): Promise<OwnerPropertyVerificationPublic | null> {
    try {
      const row = await this.db<OwnerPropertyVerificationRow>('owner_property_verifications')
        .where('user_id', userId)
        .first();
      return row ? toPublic(row) : null;
    } catch (error) {
      logger.error('Error findByUserId owner verification:', error);
      throw error;
    }
  }

  async upsert(userId: string, input: UpsertOwnerVerificationInput): Promise<OwnerPropertyVerificationPublic> {
    try {
      const payload = {
        id: uuidv4(),
        user_id: userId,
        dni_number: input.dniNumber.trim(),
        dni_front_image_url: input.dniFrontImageUrl.trim(),
        dni_back_image_url: input.dniBackImageUrl.trim(),
        utility_bill_image_urls: JSON.stringify(input.utilityBillImageUrls),
        status: OWNER_VERIFICATION_STATUS.PENDING,
        admin_notes: null,
        updated_at: this.db.fn.now(),
      };

      await this.db('owner_property_verifications')
        .insert({
          ...payload,
          created_at: this.db.fn.now(),
        })
        .onConflict('user_id')
        .merge({
          dni_number: payload.dni_number,
          dni_front_image_url: payload.dni_front_image_url,
          dni_back_image_url: payload.dni_back_image_url,
          utility_bill_image_urls: payload.utility_bill_image_urls,
          status: OWNER_VERIFICATION_STATUS.PENDING,
          admin_notes: null,
          updated_at: this.db.fn.now(),
        });

      const row = await this.db<OwnerPropertyVerificationRow>('owner_property_verifications')
        .where('user_id', userId)
        .first();
      if (!row) {
        throw new Error('Owner verification upsert failed');
      }
      return toPublic(row);
    } catch (error) {
      logger.error('Error upsert owner verification:', error);
      throw error;
    }
  }
}
