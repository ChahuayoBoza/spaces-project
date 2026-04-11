import express, { Request } from 'express';
import path from 'path';
import dotenv from 'dotenv';
import { v4 as uuidv4 } from 'uuid';

// Extend Express Request interface
declare global {
  namespace Express {
    interface Request {
      requestId?: string;
    }
  }
}
import DatabaseConnection from './infrastructure/database/connection';
import { securityMiddleware, corsMiddleware, compressionMiddleware } from './presentation/middleware/security';
import { requestLogger, errorLogger } from './presentation/middleware/logger';
import { generalRateLimit } from './presentation/middleware/rateLimiter';
import { errorHandler } from './presentation/middleware/errorHandler';
import logger from './shared/utils/logger';

// Load environment variables
dotenv.config();

class Application {
  private app: express.Application;
  private port: number;

  constructor() {
    this.app = express();
    this.port = parseInt(process.env.PORT || '3000');
    this.setupMiddleware();
    this.setupRoutes();
    this.setupErrorHandling();
  }

  private setupMiddleware(): void {
    // Request ID middleware
    this.app.use((req, res, next) => {
      req.requestId = uuidv4();
      res.setHeader('X-Request-ID', req.requestId);
      next();
    });

    // Security middleware
    this.app.use(securityMiddleware);
    this.app.use(corsMiddleware);
    this.app.use(compressionMiddleware);

    // Logging middleware
    this.app.use(requestLogger);

    // Rate limiting
    this.app.use(generalRateLimit);

    // Body parsing middleware
    this.app.use(express.json({ limit: '10mb' }));
    this.app.use(express.urlencoded({ extended: true, limit: '10mb' }));

    // Health check endpoint
    this.app.get('/health', (req, res) => {
      res.status(200).json({
        success: true,
        message: 'Server is healthy',
        timestamp: new Date().toISOString(),
        uptime: process.uptime(),
        environment: process.env.NODE_ENV,
      });
    });
  }

  private setupRoutes(): void {
    // Import routes
    const apiRoutes = require('./presentation/routes').default;

    // Root endpoint
    this.app.get('/', (req, res) => {
      res.json({
        success: true,
        message: 'Moto Rental API',
        version: '1.0.0',
        documentation: '/api/v1',
        health: '/health',
      });
    });

    // Imágenes públicas subidas (URLs guardadas en parking_spaces.images)
    this.app.use('/uploads', express.static(path.join(process.cwd(), 'uploads')));

    // API v1 routes
    this.app.use('/api/v1', apiRoutes);
  }

  private setupErrorHandling(): void {
    // Error logging middleware
    this.app.use(errorLogger);

    // Global error handler
    this.app.use(errorHandler);

    // 404 handler
    this.app.use('*', (req, res) => {
      res.status(404).json({
        success: false,
        error: 'Route not found',
        path: req.originalUrl,
        method: req.method,
      });
    });
  }

  public async start(): Promise<void> {
    try {
      // Initialize database
      await DatabaseConnection.migrate();
      logger.info('Database migrations completed');

      // Start server
      this.app.listen(this.port, () => {
        logger.info(`Server running on port ${this.port}`);
        logger.info(`Environment: ${process.env.NODE_ENV}`);
        logger.info(`Health check: http://localhost:${this.port}/health`);
      });
    } catch (error) {
      logger.error('Failed to start server:', error);
      process.exit(1);
    }
  }

  public async stop(): Promise<void> {
    try {
      await DatabaseConnection.close();
      logger.info('Server stopped gracefully');
    } catch (error) {
      logger.error('Error stopping server:', error);
    }
  }
}

// Create and start application
const app = new Application();

// Handle graceful shutdown
process.on('SIGTERM', async () => {
  logger.info('SIGTERM received, shutting down gracefully');
  await app.stop();
  process.exit(0);
});

process.on('SIGINT', async () => {
  logger.info('SIGINT received, shutting down gracefully');
  await app.stop();
  process.exit(0);
});

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
  logger.error('Uncaught Exception:', error);
  process.exit(1);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});

// Start the application
app.start().catch((error) => {
  logger.error('Failed to start application:', error);
  process.exit(1);
});

export default app;
