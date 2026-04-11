import {
  OwnerPropertyVerificationRepository,
  OwnerPropertyVerificationPublic,
  UpsertOwnerVerificationInput,
} from '../../infrastructure/repositories/OwnerPropertyVerificationRepository';

export class OwnerPropertyVerificationService {
  constructor(private readonly repo: OwnerPropertyVerificationRepository) {}

  async getMine(userId: string): Promise<OwnerPropertyVerificationPublic | null> {
    return this.repo.findByUserId(userId);
  }

  async submit(userId: string, input: UpsertOwnerVerificationInput): Promise<OwnerPropertyVerificationPublic> {
    return this.repo.upsert(userId, input);
  }
}
