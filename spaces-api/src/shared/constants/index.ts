export const HTTP_STATUS = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  UNPROCESSABLE_ENTITY: 422,
  INTERNAL_SERVER_ERROR: 500,
} as const;

export const USER_ROLES = {
  MOTORCYCLIST: 'motorcyclist',  // Usuario que busca estacionamiento
  SPACE_OWNER: 'space_owner',    // Propietario de espacios
  ADMIN: 'admin',
} as const;

export const BOOKING_STATUS = {
  PENDING: 'pending',
  CONFIRMED: 'confirmed',
  ACTIVE: 'active',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
} as const;

/** Documentación de titularidad del espacio (DNI + recibos). */
export const OWNER_VERIFICATION_STATUS = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
} as const;

/** Misma máquina de estados que titularidad; moto + tarjeta de propiedad. */
export const RIDER_VEHICLE_VERIFICATION_STATUS = OWNER_VERIFICATION_STATUS;

export const PARKING_SPACE_STATUS = {
  AVAILABLE: 'available',
  OCCUPIED: 'occupied',
  MAINTENANCE: 'maintenance',
  UNAVAILABLE: 'unavailable',
} as const;

export const PARKING_SPACE_TYPES = {
  GARAGE: 'garage',
  COVERED: 'covered',
  OUTDOOR: 'outdoor',
  SECURE: 'secure',
  STREET: 'street',
  PRIVATE: 'private',
} as const;

export const PARKING_SPACE_FEATURES = {
  SECURITY_CAMERAS: 'security_cameras',
  LIGHTING: 'lighting',
  COVERED: 'covered',
  ELECTRIC_OUTLET: 'electric_outlet',
  WATER_ACCESS: 'water_access',
  TOOL_ACCESS: 'tool_access',
  SECURITY_GUARD: 'security_guard',
  GATED: 'gated',
} as const;

export const VALIDATION_RULES = {
  PASSWORD_MIN_LENGTH: 8,
  PASSWORD_MAX_LENGTH: 128,
  NAME_MIN_LENGTH: 2,
  NAME_MAX_LENGTH: 50,
  EMAIL_MAX_LENGTH: 255,
  PHONE_MAX_LENGTH: 20,
  DESCRIPTION_MAX_LENGTH: 1000,
  PRICE_MIN: 0,
  PRICE_MAX: 10000,
} as const;

export const FILE_UPLOAD = {
  MAX_SIZE: 5 * 1024 * 1024, // 5MB
  ALLOWED_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
  UPLOAD_PATH: './uploads',
} as const;

export const RATE_LIMITS = {
  WINDOW_MS: 15 * 60 * 1000, // 15 minutes
  MAX_REQUESTS: 100,
  AUTH_WINDOW_MS: 15 * 60 * 1000, // 15 minutes
  AUTH_MAX_REQUESTS: 5,
} as const;
