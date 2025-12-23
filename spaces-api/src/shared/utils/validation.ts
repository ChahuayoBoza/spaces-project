import Joi from 'joi';
import { VALIDATION_RULES } from '../constants';

// Common validation schemas
export const commonSchemas = {
  id: Joi.string().uuid().required(),
  email: Joi.string().email().max(VALIDATION_RULES.EMAIL_MAX_LENGTH).required(),
  password: Joi.string()
    .min(VALIDATION_RULES.PASSWORD_MIN_LENGTH)
    .max(VALIDATION_RULES.PASSWORD_MAX_LENGTH)
    .pattern(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]/)
    .required()
    .messages({
      'string.pattern.base': 'Password must contain at least one lowercase letter, one uppercase letter, one number, and one special character',
    }),
  name: Joi.string()
    .min(VALIDATION_RULES.NAME_MIN_LENGTH)
    .max(VALIDATION_RULES.NAME_MAX_LENGTH)
    .pattern(/^[a-zA-Z\s]+$/)
    .required()
    .messages({
      'string.pattern.base': 'Name can only contain letters and spaces',
    }),
  phone: Joi.string().max(VALIDATION_RULES.PHONE_MAX_LENGTH).optional(),
  description: Joi.string().max(VALIDATION_RULES.DESCRIPTION_MAX_LENGTH).optional(),
  price: Joi.number().min(VALIDATION_RULES.PRICE_MIN).max(VALIDATION_RULES.PRICE_MAX).required(),
  pagination: {
    page: Joi.number().integer().min(1).default(1),
    limit: Joi.number().integer().min(1).max(100).default(10),
    sortBy: Joi.string().optional(),
    sortOrder: Joi.string().valid('asc', 'desc').default('asc'),
  },
  location: Joi.object({
    latitude: Joi.number().min(-90).max(90).optional(),
    longitude: Joi.number().min(-180).max(180).optional(),
    address: Joi.string().optional(),
    city: Joi.string().optional(),
    country: Joi.string().optional(),
    district: Joi.string().optional(),
  }),
  dateRange: Joi.object({
    startDate: Joi.date().iso().required(),
    endDate: Joi.date().iso().greater(Joi.ref('startDate')).required(),
  }),
};

// Validation middleware factory
export const validate = (schema: Joi.ObjectSchema, property: 'body' | 'query' | 'params' = 'body') => {
  return (req: any, res: any, next: any) => {
    const { error, value } = schema.validate(req[property], {
      abortEarly: false,
      stripUnknown: true,
    });

    if (error) {
      const errors: Record<string, string[]> = {};
      error.details.forEach((detail) => {
        const key = detail.path.join('.');
        if (!errors[key]) {
          errors[key] = [];
        }
        errors[key].push(detail.message);
      });

      return res.status(400).json({
        success: false,
        message: 'Validation failed',
        errors,
      });
    }

    req[property] = value;
    next();
  };
};

// Sanitize input to prevent XSS
export const sanitizeInput = (input: string): string => {
  return input
    .replace(/[<>]/g, '') // Remove < and >
    .replace(/javascript:/gi, '') // Remove javascript: protocol
    .replace(/on\w+=/gi, '') // Remove event handlers
    .trim();
};

// Validate file upload
export const validateFileUpload = (file: any): boolean => {
  if (!file) return false;
  
  const { size, mimetype } = file;
  
  // Check file size
  if (size > 5 * 1024 * 1024) { // 5MB
    return false;
  }
  
  // Check file type
  const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
  if (!allowedTypes.includes(mimetype)) {
    return false;
  }
  
  return true;
};
