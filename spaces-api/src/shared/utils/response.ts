import { Response } from 'express';
import { HTTP_STATUS } from '../constants';
import { ApiResponse, PaginatedResponse } from '../types';

export class ResponseHelper {
  static success<T>(res: Response, data: T, message?: string, statusCode: number = HTTP_STATUS.OK): void {
    const response: ApiResponse<T> = {
      success: true,
      data,
      message,
    };
    res.status(statusCode).json(response);
  }

  static created<T>(res: Response, data: T, message?: string): void {
    this.success(res, data, message, HTTP_STATUS.CREATED);
  }

  static noContent(res: Response, message?: string): void {
    const response: ApiResponse = {
      success: true,
      message: message || 'No content',
    };
    res.status(HTTP_STATUS.NO_CONTENT).json(response);
  }

  static error(
    res: Response,
    message: string,
    statusCode: number = HTTP_STATUS.INTERNAL_SERVER_ERROR,
    errors?: Record<string, string[]>
  ): void {
    const response: ApiResponse = {
      success: false,
      error: message,
      errors,
    };
    res.status(statusCode).json(response);
  }

  static badRequest(res: Response, message: string, errors?: Record<string, string[]>): void {
    this.error(res, message, HTTP_STATUS.BAD_REQUEST, errors);
  }

  static unauthorized(res: Response, message: string = 'Unauthorized'): void {
    this.error(res, message, HTTP_STATUS.UNAUTHORIZED);
  }

  static forbidden(res: Response, message: string = 'Forbidden'): void {
    this.error(res, message, HTTP_STATUS.FORBIDDEN);
  }

  static notFound(res: Response, message: string = 'Not found'): void {
    this.error(res, message, HTTP_STATUS.NOT_FOUND);
  }

  static conflict(res: Response, message: string): void {
    this.error(res, message, HTTP_STATUS.CONFLICT);
  }

  static unprocessableEntity(res: Response, message: string, errors?: Record<string, string[]>): void {
    this.error(res, message, HTTP_STATUS.UNPROCESSABLE_ENTITY, errors);
  }

  static paginated<T>(
    res: Response,
    data: T[],
    pagination: {
      page: number;
      limit: number;
      total: number;
      totalPages: number;
      hasNext: boolean;
      hasPrev: boolean;
    },
    message?: string
  ): void {
    const response: PaginatedResponse<T> = {
      data,
      pagination,
    };

    const apiResponse: ApiResponse<PaginatedResponse<T>> = {
      success: true,
      data: response,
      message,
    };

    res.status(HTTP_STATUS.OK).json(apiResponse);
  }
}
