import { Request, Response, NextFunction } from 'express';
import { AuthService } from '../../application/services/AuthService';
import { UserRepository } from '../../infrastructure/repositories/UserRepository';
import { ResponseHelper } from '../../shared/utils/response';
import { validate, commonSchemas } from '../../shared/utils/validation';
import { USER_ROLES } from '../../shared/constants';
import Joi from 'joi';
import logger from '../../shared/utils/logger';

export class AuthController {
  private authService: AuthService;

  constructor() {
    const userRepository = new UserRepository();
    this.authService = new AuthService(userRepository);
  }

  // Validation schemas
  private registerSchema = Joi.object({
    email: commonSchemas.email,
    password: commonSchemas.password,
    firstName: commonSchemas.name,
    lastName: commonSchemas.name,
    phone: commonSchemas.phone,
    role: Joi.string().valid(...Object.values(USER_ROLES)).default(USER_ROLES.MOTORCYCLIST),
  });

  private loginSchema = Joi.object({
    email: commonSchemas.email,
    password: Joi.string().required(),
  });

  private changePasswordSchema = Joi.object({
    currentPassword: Joi.string().required(),
    newPassword: commonSchemas.password,
  });

  private resetPasswordSchema = Joi.object({
    email: commonSchemas.email,
  });

  // Controller methods
  public register = [
    validate(this.registerSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const result = await this.authService.register(req.body);
        
        ResponseHelper.created(res, {
          user: result.user.toJSON(),
          token: result.token,
          refreshToken: result.refreshToken,
        }, 'User registered successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public login = [
    validate(this.loginSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const result = await this.authService.login(req.body);
        
        ResponseHelper.success(res, {
          user: result.user.toJSON(),
          token: result.token,
          refreshToken: result.refreshToken,
        }, 'Login successful');
      } catch (error) {
        next(error);
      }
    },
  ];

  public refreshToken = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const { refreshToken } = req.body;
      
      if (!refreshToken) {
        return ResponseHelper.badRequest(res, 'Refresh token is required');
      }

      const result = await this.authService.refreshToken(refreshToken);
      
      ResponseHelper.success(res, result, 'Token refreshed successfully');
    } catch (error) {
      next(error);
    }
  };

  public changePassword = [
    validate(this.changePasswordSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const userId = (req as any).user.userId;
        const { currentPassword, newPassword } = req.body;
        
        await this.authService.changePassword(userId, currentPassword, newPassword);
        
        ResponseHelper.success(res, null, 'Password changed successfully');
      } catch (error) {
        next(error);
      }
    },
  ];

  public resetPassword = [
    validate(this.resetPasswordSchema),
    async (req: Request, res: Response, next: NextFunction): Promise<void> => {
      try {
        const { email } = req.body;
        
        await this.authService.resetPassword(email);
        
        ResponseHelper.success(res, null, 'Password reset email sent if account exists');
      } catch (error) {
        next(error);
      }
    },
  ];

  public logout = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      // In a real implementation, you would:
      // 1. Add the token to a blacklist
      // 2. Remove refresh token from database
      // 3. Clear any server-side sessions
      
      logger.info(`User logged out: ${(req as any).user?.userId}`);
      
      ResponseHelper.success(res, null, 'Logged out successfully');
    } catch (error) {
      next(error);
    }
  };

  public getProfile = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const userId = (req as any).user.userId;
      const userRepository = new UserRepository();
      const user = await userRepository.findById(userId);
      
      if (!user) {
        return ResponseHelper.notFound(res, 'User not found');
      }
      
      ResponseHelper.success(res, user.toJSON(), 'Profile retrieved successfully');
    } catch (error) {
      next(error);
    }
  };
}
