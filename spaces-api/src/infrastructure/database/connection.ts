import knex, { Knex } from 'knex';
import config from '../../../knexfile';
import logger from '../../shared/utils/logger';

class DatabaseConnection {
  private static instance: Knex;

  public static getInstance(): Knex {
    if (!DatabaseConnection.instance) {
      const environment = process.env['NODE_ENV'] || 'development';
      const configForEnv = config[environment];
      if (!configForEnv) {
        throw new Error(`Database configuration not found for environment: ${environment}`);
      }
      DatabaseConnection.instance = knex(configForEnv);
      
      // Test connection
      DatabaseConnection.instance.raw('SELECT 1')
        .then(() => {
          logger.info('Database connected successfully');
        })
        .catch((error) => {
          logger.error('Database connection failed:', error);
          process.exit(1);
        });
    }
    return DatabaseConnection.instance;
  }

  public static async close(): Promise<void> {
    if (DatabaseConnection.instance) {
      await DatabaseConnection.instance.destroy();
      DatabaseConnection.instance = null as any;
      logger.info('Database connection closed');
    }
  }

  public static async migrate(): Promise<void> {
    const db = DatabaseConnection.getInstance();
    try {
      await db.migrate.latest();
      logger.info('Database migrations completed');
    } catch (error) {
      logger.error('Database migration failed:', error);
      throw error;
    }
  }

  public static async rollback(): Promise<void> {
    const db = DatabaseConnection.getInstance();
    try {
      await db.migrate.rollback();
      logger.info('Database rollback completed');
    } catch (error) {
      logger.error('Database rollback failed:', error);
      throw error;
    }
  }

  public static async seed(): Promise<void> {
    const db = DatabaseConnection.getInstance();
    try {
      await db.seed.run();
      logger.info('Database seeding completed');
    } catch (error) {
      logger.error('Database seeding failed:', error);
      throw error;
    }
  }
}

export default DatabaseConnection;
