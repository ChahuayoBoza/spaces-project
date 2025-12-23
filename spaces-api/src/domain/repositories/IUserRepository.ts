import { User } from '../entities/User';
import { Email } from '../value-objects/Email';

export interface IUserRepository {
  findById(id: string): Promise<User | null>;
  findByEmail(email: Email): Promise<User | null>;
  findByPhone(phone: string): Promise<User | null>;
  findAll(filters?: {
    role?: string;
    isActive?: boolean;
    isEmailVerified?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<User[]>;
  save(user: User): Promise<User>;
  update(user: User): Promise<User>;
  delete(id: string): Promise<void>;
  exists(id: string): Promise<boolean>;
  count(filters?: {
    role?: string;
    isActive?: boolean;
    isEmailVerified?: boolean;
  }): Promise<number>;
}
