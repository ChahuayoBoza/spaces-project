import { Request, Response, NextFunction } from 'express';
import { AppError } from '../../shared/errors';
import { ResponseHelper } from '../../shared/utils/response';
import logger from '../../shared/utils/logger';

export const errorHandler = (
  error: Error,
  req: Request,
  res: Response,
  next: NextFunction
): void => {
  logger.error('Error occurred:', {
    error: error.message,
    stack: error.stack,
    url: req.url,
    method: req.method,
    ip: req.ip,
    userAgent: req.get('User-Agent'),
  });

  // Handle known application errors
  if (error instanceof AppError) {
    ResponseHelper.error(res, error.message, error.statusCode);
    return;
  }

  // Handle JWT errors
  if (error.name === 'JsonWebTokenError') {
    ResponseHelper.unauthorized(res, 'Invalid token');
    return;
  }

  if (error.name === 'TokenExpiredError') {
    ResponseHelper.unauthorized(res, 'Token expired');
    return;
  }

  // Handle validation errors
  if (error.name === 'ValidationError') {
    ResponseHelper.badRequest(res, 'Validation failed');
    return;
  }

  // Handle database errors
  if (error.name === 'DatabaseError') {
    ResponseHelper.error(res, 'Database operation failed', 500);
    return;
  }

  // Multer (tamaño / tipo de archivo)
  if (error.name === 'MulterError') {
    const msg = error.message || 'Error de subida';
    if (msg.includes('LIMIT_FILE_SIZE') || msg.includes('File too large')) {
      ResponseHelper.badRequest(res, 'Imagen demasiado grande (máx. 5 MB)');
      return;
    }
    if (msg.includes('Unexpected field')) {
      ResponseHelper.badRequest(res, 'Campo de archivo inesperado');
      return;
    }
    ResponseHelper.badRequest(res, msg);
    return;
  }

  // Handle rate limit errors
  if (error.message.includes('Too many requests')) {
    ResponseHelper.error(res, 'Too many requests', 429);
    return;
  }

  // Default error response
  const message = process.env.NODE_ENV === 'production' 
    ? 'Internal server error' 
    : error.message;

  ResponseHelper.error(res, message, 500);
};
