import jwt from 'jsonwebtoken';
import { User } from '../../domain/entities/User';
import { Email } from '../../domain/value-objects/Email';
import { Password } from '../../domain/value-objects/Password';
import { IUserRepository } from '../../domain/repositories/IUserRepository';
import { AuthenticationError, NotFoundError, ConflictError } from '../../shared/errors';
import { JwtPayload } from '../../shared/types';
import logger from '../../shared/utils/logger';

export interface RegisterUserData {
  email: string;
  password: string;
  firstName: string;
  lastName: string;
  phone?: string;
  role?: string;
}

export interface LoginCredentials {
  email: string;
  password: string;
}

export interface AuthResult {
  user: User;
  token: string;
  refreshToken: string;
}

export class AuthService {
  constructor(private userRepository: IUserRepository) {}

  async register(data: RegisterUserData): Promise<AuthResult> {
    try {
      // Check if user already exists
      const existingUser = await this.userRepository.findByEmail(new Email(data.email));
      if (existingUser) {
        throw new ConflictError('User with this email already exists');
      }

      // Check if phone is already taken (if provided)
      if (data.phone) {
        const existingPhoneUser = await this.userRepository.findByPhone(data.phone);
        if (existingPhoneUser) {
          throw new ConflictError('User with this phone number already exists');
        }
      }

      // Create new user
      const user = new User({
        email: data.email,
        password: data.password,
        firstName: data.firstName,
        lastName: data.lastName,
        phone: data.phone,
        role: data.role || 'user',
        isEmailVerified: false,
        isActive: true,
      });

      // Save user to database
      const savedUser = await this.userRepository.save(user);

      // Generate tokens
      const token = this.generateAccessToken(savedUser);
      const refreshToken = this.generateRefreshToken(savedUser);

      logger.info(`User registered successfully: ${savedUser.email.getValue()}`);

      return {
        user: savedUser,
        token,
        refreshToken,
      };
    } catch (error) {
      logger.error('Error in user registration:', error);
      throw error;
    }
  }

  async login(credentials: LoginCredentials): Promise<AuthResult> {
    try {
      // Find user by email
      const user = await this.userRepository.findByEmail(new Email(credentials.email));
      if (!user) {
        throw new AuthenticationError('Invalid email or password');
      }

      // Check if user is active
      if (!user.isActive) {
        throw new AuthenticationError('Account is deactivated');
      }

      // Verify password
      const isPasswordValid = await user.verifyPassword(credentials.password);
      if (!isPasswordValid) {
        throw new AuthenticationError('Invalid email or password');
      }

      // Generate tokens
      const token = this.generateAccessToken(user);
      const refreshToken = this.generateRefreshToken(user);

      logger.info(`User logged in successfully: ${user.email.getValue()}`);

      return {
        user,
        token,
        refreshToken,
      };
    } catch (error) {
      logger.error('Error in user login:', error);
      throw error;
    }
  }

  async refreshToken(refreshToken: string): Promise<{ token: string; refreshToken: string }> {
    try {
      const decoded = jwt.verify(refreshToken, process.env['JWT_SECRET']!) as JwtPayload;
      
      const user = await this.userRepository.findById(decoded.userId);
      if (!user) {
        throw new AuthenticationError('User not found');
      }

      if (!user.isActive) {
        throw new AuthenticationError('Account is deactivated');
      }

      const newToken = this.generateAccessToken(user);
      const newRefreshToken = this.generateRefreshToken(user);

      return {
        token: newToken,
        refreshToken: newRefreshToken,
      };
    } catch (error) {
      logger.error('Error refreshing token:', error);
      throw new AuthenticationError('Invalid refresh token');
    }
  }

  async verifyToken(token: string): Promise<JwtPayload> {
    try {
      const decoded = jwt.verify(token, process.env['JWT_SECRET']!) as JwtPayload;
      
      const user = await this.userRepository.findById(decoded.userId);
      if (!user) {
        throw new AuthenticationError('User not found');
      }

      if (!user.isActive) {
        throw new AuthenticationError('Account is deactivated');
      }

      return decoded;
    } catch (error) {
      logger.error('Error verifying token:', error);
      throw new AuthenticationError('Invalid token');
    }
  }

  async changePassword(userId: string, currentPassword: string, newPassword: string): Promise<void> {
    try {
      const user = await this.userRepository.findById(userId);
      if (!user) {
        throw new NotFoundError('User not found');
      }

      // Verify current password
      const isCurrentPasswordValid = await user.verifyPassword(currentPassword);
      if (!isCurrentPasswordValid) {
        throw new AuthenticationError('Current password is incorrect');
      }

      // Create new password
      const newPasswordObj = new Password(newPassword);
      
      // Update user with new password
      const updatedUser = new User({
        ...user.toJSON(),
        password: newPasswordObj.getHashedValue(),
      });

      await this.userRepository.update(updatedUser);

      logger.info(`Password changed successfully for user: ${user.email.getValue()}`);
    } catch (error) {
      logger.error('Error changing password:', error);
      throw error;
    }
  }

  async resetPassword(email: string): Promise<void> {
    try {
      const user = await this.userRepository.findByEmail(new Email(email));
      if (!user) {
        // Don't reveal if email exists or not for security
        logger.info(`Password reset requested for non-existent email: ${email}`);
        return;
      }

      // TODO: Implement email sending logic
      // For now, just log the request
      logger.info(`Password reset requested for user: ${user.email.getValue()}`);
      
      // In a real implementation, you would:
      // 1. Generate a secure reset token
      // 2. Store it in database with expiration
      // 3. Send email with reset link
    } catch (error) {
      logger.error('Error requesting password reset:', error);
      throw error;
    }
  }

  private generateAccessToken(user: User): string {
    const payload: JwtPayload = {
      userId: user.id,
      email: user.email.getValue(),
      role: user.role,
    };

    const secret = process.env['JWT_SECRET'];
    if (!secret) {
      throw new Error('JWT_SECRET is not defined');
    }

    return jwt.sign(payload, secret, {
      expiresIn: process.env['JWT_EXPIRES_IN'] || '1h',
    } as jwt.SignOptions);
  }

  private generateRefreshToken(user: User): string {
    const payload: JwtPayload = {
      userId: user.id,
      email: user.email.getValue(),
      role: user.role,
    };

    const secret = process.env['JWT_SECRET'];
    if (!secret) {
      throw new Error('JWT_SECRET is not defined');
    }

    return jwt.sign(payload, secret, {
      expiresIn: '7d',
    } as jwt.SignOptions);
  }
}
