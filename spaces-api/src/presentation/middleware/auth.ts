import { Request, Response, NextFunction } from 'express';
import { AuthService } from '../../application/services/AuthService';
import { UserRepository } from '../../infrastructure/repositories/UserRepository';
import { AuthenticationError, AuthorizationError } from '../../shared/errors';
import { RequestWithUser } from '../../shared/types';
import logger from '../../shared/utils/logger';

export class AuthMiddleware {
  private authService: AuthService;

  constructor() {
    const userRepository = new UserRepository();
    this.authService = new AuthService(userRepository);
  }

  authenticate = async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
    try {
      const authHeader = req.headers.authorization;
      
      if (!authHeader || !authHeader.startsWith('Bearer ')) {
        throw new AuthenticationError('No token provided');
      }

      const token = authHeader.substring(7); // Remove 'Bearer ' prefix
      
      const decoded = await this.authService.verifyToken(token);
      req.user = decoded;
      
      next();
    } catch (error) {
      logger.error('Authentication error:', error);
      next(error);
    }
  };

  authorize = (roles: string[]) => {
    return (req: RequestWithUser, res: Response, next: NextFunction): void => {
      try {
        if (!req.user) {
          throw new AuthenticationError('User not authenticated');
        }

        if (!roles.includes(req.user.role)) {
          throw new AuthorizationError('Insufficient permissions');
        }

        next();
      } catch (error) {
        logger.error('Authorization error:', error);
        next(error);
      }
    };
  };

  optionalAuth = async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
    try {
      const authHeader = req.headers.authorization;
      
      if (authHeader && authHeader.startsWith('Bearer ')) {
        const token = authHeader.substring(7);
        const decoded = await this.authService.verifyToken(token);
        req.user = decoded;
      }
      
      next();
    } catch (error) {
      // For optional auth, we don't throw errors, just continue without user
      next();
    }
  };

  requireOwnerOrAdmin = (req: RequestWithUser, res: Response, next: NextFunction): void => {
    try {
      if (!req.user) {
        throw new AuthenticationError('User not authenticated');
      }

      if (!['space_owner', 'admin'].includes(req.user.role)) {
        throw new AuthorizationError('Owner or admin access required');
      }

      next();
    } catch (error) {
      logger.error('Owner/Admin authorization error:', error);
      next(error);
    }
  };

  requireAdmin = (req: RequestWithUser, res: Response, next: NextFunction): void => {
    try {
      if (!req.user) {
        throw new AuthenticationError('User not authenticated');
      }

      if (req.user.role !== 'admin') {
        throw new AuthorizationError('Admin access required');
      }

      next();
    } catch (error) {
      logger.error('Admin authorization error:', error);
      next(error);
    }
  };
}
