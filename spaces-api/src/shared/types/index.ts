export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  message?: string;
  error?: string;
  errors?: Record<string, string[]>;
}

export interface PaginationParams {
  page: number;
  limit: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

export interface PaginatedResponse<T> {
  data: T[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
    hasNext: boolean;
    hasPrev: boolean;
  };
}

export interface DatabaseConfig {
  host: string;
  port: number;
  database: string;
  user: string;
  password: string;
  ssl?: boolean;
}

export interface JwtPayload {
  userId: string;
  email: string;
  role: string;
  iat?: number;
  exp?: number;
}

import { Request } from 'express';

export interface RequestWithUser extends Request {
  user?: JwtPayload;
  requestId?: string;
}

export interface FileUpload {
  fieldname: string;
  originalname: string;
  encoding: string;
  mimetype: string;
  size: number;
  destination: string;
  filename: string;
  path: string;
}

export interface Location {
  latitude: number;
  longitude: number;
  address?: string;
  city?: string;
  country?: string;
}

export interface SearchFilters {
  location?: Location;
  radius?: number; // in kilometers
  priceMin?: number;
  priceMax?: number;
  type?: string;
  availableFrom?: Date;
  availableTo?: Date;
  features?: string[];
}

export interface BookingPeriod {
  startDate: Date;
  endDate: Date;
  totalDays: number;
  totalPrice: number;
}

export interface NotificationData {
  type: 'booking_created' | 'booking_confirmed' | 'booking_cancelled' | 'payment_received';
  userId: string;
  title: string;
  message: string;
  data?: Record<string, any>;
}
