import morgan from 'morgan';
import logger from '../../shared/utils/logger';

// Custom token for request ID
morgan.token('requestId', (req: any) => req.requestId || 'unknown');

// Custom token for user ID
morgan.token('userId', (req: any) => req.user?.userId || 'anonymous');

// Custom format for development
const developmentFormat = ':method :url :status :response-time ms - :res[content-length] - :userId';

// Custom format for production
const productionFormat = ':remote-addr :method :url :status :response-time ms :res[content-length] :userId :requestId';

// Create stream for winston
const stream = {
  write: (message: string) => {
    logger.info(message.trim());
  },
};

export const requestLogger = morgan(
  process.env.NODE_ENV === 'production' ? productionFormat : developmentFormat,
  {
    stream,
    skip: (req, res) => {
      // Skip logging for health checks
      return req.url === '/health' && res.statusCode < 400;
    },
  }
);

export const errorLogger = morgan(
  ':remote-addr :method :url :status :response-time ms :res[content-length] :userId :requestId - ERROR',
  {
    stream: {
      write: (message: string) => {
        logger.error(message.trim());
      },
    },
    skip: (req, res) => res.statusCode < 400,
  }
);
