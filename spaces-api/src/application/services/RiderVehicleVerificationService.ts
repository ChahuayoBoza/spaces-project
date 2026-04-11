import {
  RiderVehicleVerificationPublic,
  RiderVehicleVerificationRepository,
  UpsertRiderVehicleVerificationInput,
} from '../../infrastructure/repositories/RiderVehicleVerificationRepository';

export class RiderVehicleVerificationService {
  constructor(private readonly repo: RiderVehicleVerificationRepository) {}

  async getMine(userId: string): Promise<RiderVehicleVerificationPublic | null> {
    return this.repo.findByUserId(userId);
  }

  async submit(userId: string, input: UpsertRiderVehicleVerificationInput): Promise<RiderVehicleVerificationPublic> {
    return this.repo.upsert(userId, input);
  }
}
