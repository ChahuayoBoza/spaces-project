import { Knex } from 'knex';
import { User, UserProps } from '../../domain/entities/User';
import { Email } from '../../domain/value-objects/Email';
import { IUserRepository } from '../../domain/repositories/IUserRepository';
import DatabaseConnection from '../database/connection';
import logger from '../../shared/utils/logger';

export class UserRepository implements IUserRepository {
  private db: Knex;

  constructor() {
    this.db = DatabaseConnection.getInstance();
  }

  async findById(id: string): Promise<User | null> {
    try {
      const userData = await this.db('users').where('id', id).first();
      return userData ? this.mapToEntity(userData) : null;
    } catch (error) {
      logger.error('Error finding user by ID:', error);
      throw error;
    }
  }

  async findByEmail(email: Email): Promise<User | null> {
    try {
      const userData = await this.db('users').where('email', email.getValue()).first();
      return userData ? this.mapToEntity(userData) : null;
    } catch (error) {
      logger.error('Error finding user by email:', error);
      throw error;
    }
  }

  async findByPhone(phone: string): Promise<User | null> {
    try {
      const userData = await this.db('users').where('phone', phone).first();
      return userData ? this.mapToEntity(userData) : null;
    } catch (error) {
      logger.error('Error finding user by phone:', error);
      throw error;
    }
  }

  async findAll(filters?: {
    role?: string;
    isActive?: boolean;
    isEmailVerified?: boolean;
    limit?: number;
    offset?: number;
  }): Promise<User[]> {
    try {
      let query = this.db('users');

      if (filters) {
        if (filters.role) {
          query = query.where('role', filters.role);
        }
        if (filters.isActive !== undefined) {
          query = query.where('is_active', filters.isActive);
        }
        if (filters.isEmailVerified !== undefined) {
          query = query.where('is_email_verified', filters.isEmailVerified);
        }
        if (filters.limit) {
          query = query.limit(filters.limit);
        }
        if (filters.offset) {
          query = query.offset(filters.offset);
        }
      }

      const usersData = await query.orderBy('created_at', 'desc');
      return usersData.map(userData => this.mapToEntity(userData));
    } catch (error) {
      logger.error('Error finding users:', error);
      throw error;
    }
  }

  async save(user: User): Promise<User> {
    try {
      const userData = this.mapToDatabase(user);
      const [savedUser] = await this.db('users').insert(userData).returning('*');
      return this.mapToEntity(savedUser);
    } catch (error) {
      logger.error('Error saving user:', error);
      throw error;
    }
  }

  async update(user: User): Promise<User> {
    try {
      const userData = this.mapToDatabase(user);
      const [updatedUser] = await this.db('users')
        .where('id', user.id)
        .update({
          ...userData,
          updated_at: new Date(),
        })
        .returning('*');
      return this.mapToEntity(updatedUser);
    } catch (error) {
      logger.error('Error updating user:', error);
      throw error;
    }
  }

  async delete(id: string): Promise<void> {
    try {
      await this.db('users').where('id', id).del();
    } catch (error) {
      logger.error('Error deleting user:', error);
      throw error;
    }
  }

  async exists(id: string): Promise<boolean> {
    try {
      const count = await this.db('users').where('id', id).count('* as count').first();
      return parseInt(count?.count as string) > 0;
    } catch (error) {
      logger.error('Error checking user existence:', error);
      throw error;
    }
  }

  async count(filters?: {
    role?: string;
    isActive?: boolean;
    isEmailVerified?: boolean;
  }): Promise<number> {
    try {
      let query = this.db('users');

      if (filters) {
        if (filters.role) {
          query = query.where('role', filters.role);
        }
        if (filters.isActive !== undefined) {
          query = query.where('is_active', filters.isActive);
        }
        if (filters.isEmailVerified !== undefined) {
          query = query.where('is_email_verified', filters.isEmailVerified);
        }
      }

      const result = await query.count('* as count').first();
      return parseInt(result?.count as string);
    } catch (error) {
      logger.error('Error counting users:', error);
      throw error;
    }
  }

  private mapToEntity(userData: any): User {
    const userProps: UserProps = {
      id: userData.id,
      email: userData.email,
      password: userData.password_hash,
      firstName: userData.first_name,
      lastName: userData.last_name,
      phone: userData.phone,
      role: userData.role,
      isEmailVerified: userData.is_email_verified,
      isActive: userData.is_active,
      profileImage: userData.profile_image,
      createdAt: userData.created_at,
      updatedAt: userData.updated_at,
    };

    return new User(userProps);
  }

  private mapToDatabase(user: User): any {
    return {
      id: user.id,
      email: user.email.getValue(),
      password_hash: user.password.getHashedValue(),
      first_name: user.firstName,
      last_name: user.lastName,
      phone: user.phone,
      role: user.role,
      is_email_verified: user.isEmailVerified,
      is_active: user.isActive,
      profile_image: user.profileImage,
      created_at: user.createdAt,
      updated_at: user.updatedAt,
    };
  }
}
