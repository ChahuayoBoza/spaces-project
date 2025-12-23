import request from 'supertest';
import express from 'express';
import { AuthController } from '../AuthController';
import { AuthService } from '../../../application/services/AuthService';
import { UserRepository } from '../../../infrastructure/repositories/UserRepository';

// Mock the AuthService
jest.mock('../../../application/services/AuthService');

describe('AuthController', () => {
  let app: express.Application;
  let authController: AuthController;
  let mockAuthService: jest.Mocked<AuthService>;

  beforeEach(() => {
    app = express();
    app.use(express.json());
    
    authController = new AuthController();
    mockAuthService = new AuthService(new UserRepository()) as jest.Mocked<AuthService>;
    
    // Setup routes
    app.post('/register', authController.register);
    app.post('/login', authController.login);
    app.post('/refresh-token', authController.refreshToken);
    app.post('/change-password', authController.changePassword);
    app.post('/reset-password', authController.resetPassword);
    app.post('/logout', authController.logout);
    app.get('/profile', authController.getProfile);
  });

  describe('POST /register', () => {
    const validRegisterData = {
      email: 'test@example.com',
      password: 'Password123!',
      firstName: 'John',
      lastName: 'Doe',
      phone: '+1234567890',
    };

    it('should register a new user successfully', async () => {
      const mockResult = {
        user: {
          id: 'user-id',
          email: 'test@example.com',
          firstName: 'John',
          lastName: 'Doe',
          role: 'user',
        },
        token: 'jwt-token',
        refreshToken: 'refresh-token',
      };

      // Mock the AuthService method
      (AuthService.prototype.register as jest.Mock).mockResolvedValue(mockResult);

      const response = await request(app)
        .post('/register')
        .send(validRegisterData)
        .expect(201);

      expect(response.body).toMatchObject({
        success: true,
        data: mockResult,
        message: 'User registered successfully',
      });
    });

    it('should return validation error for invalid data', async () => {
      const invalidData = {
        email: 'invalid-email',
        password: 'weak',
        firstName: 'A',
        lastName: 'B',
      };

      const response = await request(app)
        .post('/register')
        .send(invalidData)
        .expect(400);

      expect(response.body).toMatchObject({
        success: false,
        message: 'Validation failed',
      });
      expect(response.body.errors).toBeDefined();
    });

    it('should handle service errors', async () => {
      (AuthService.prototype.register as jest.Mock).mockRejectedValue(
        new Error('Email already exists')
      );

      const response = await request(app)
        .post('/register')
        .send(validRegisterData)
        .expect(500);

      expect(response.body.success).toBe(false);
    });
  });

  describe('POST /login', () => {
    const validLoginData = {
      email: 'test@example.com',
      password: 'Password123!',
    };

    it('should login user successfully', async () => {
      const mockResult = {
        user: {
          id: 'user-id',
          email: 'test@example.com',
          firstName: 'John',
          lastName: 'Doe',
          role: 'user',
        },
        token: 'jwt-token',
        refreshToken: 'refresh-token',
      };

      (AuthService.prototype.login as jest.Mock).mockResolvedValue(mockResult);

      const response = await request(app)
        .post('/login')
        .send(validLoginData)
        .expect(200);

      expect(response.body).toMatchObject({
        success: true,
        data: mockResult,
        message: 'Login successful',
      });
    });

    it('should return validation error for missing email', async () => {
      const invalidData = {
        password: 'Password123!',
      };

      const response = await request(app)
        .post('/login')
        .send(invalidData)
        .expect(400);

      expect(response.body).toMatchObject({
        success: false,
        message: 'Validation failed',
      });
    });
  });

  describe('POST /refresh-token', () => {
    it('should refresh token successfully', async () => {
      const mockResult = {
        token: 'new-jwt-token',
        refreshToken: 'new-refresh-token',
      };

      (AuthService.prototype.refreshToken as jest.Mock).mockResolvedValue(mockResult);

      const response = await request(app)
        .post('/refresh-token')
        .send({ refreshToken: 'valid-refresh-token' })
        .expect(200);

      expect(response.body).toMatchObject({
        success: true,
        data: mockResult,
        message: 'Token refreshed successfully',
      });
    });

    it('should return error for missing refresh token', async () => {
      const response = await request(app)
        .post('/refresh-token')
        .send({})
        .expect(400);

      expect(response.body).toMatchObject({
        success: false,
        error: 'Refresh token is required',
      });
    });
  });

  describe('POST /change-password', () => {
    it('should change password successfully', async () => {
      // Mock the request with user
      const mockReq = {
        user: { userId: 'user-id' },
        body: {
          currentPassword: 'OldPassword123!',
          newPassword: 'NewPassword123!',
        },
      };

      (AuthService.prototype.changePassword as jest.Mock).mockResolvedValue(undefined);

      const response = await request(app)
        .post('/change-password')
        .send(mockReq.body)
        .expect(200);

      expect(response.body).toMatchObject({
        success: true,
        message: 'Password changed successfully',
      });
    });
  });

  describe('POST /reset-password', () => {
    it('should request password reset successfully', async () => {
      (AuthService.prototype.resetPassword as jest.Mock).mockResolvedValue(undefined);

      const response = await request(app)
        .post('/reset-password')
        .send({ email: 'test@example.com' })
        .expect(200);

      expect(response.body).toMatchObject({
        success: true,
        message: 'Password reset email sent if account exists',
      });
    });
  });

  describe('POST /logout', () => {
    it('should logout successfully', async () => {
      const response = await request(app)
        .post('/logout')
        .expect(200);

      expect(response.body).toMatchObject({
        success: true,
        message: 'Logged out successfully',
      });
    });
  });
});
