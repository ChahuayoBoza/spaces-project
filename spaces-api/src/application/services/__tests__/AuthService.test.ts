import { AuthService } from '../AuthService';
import { UserRepository } from '../../../infrastructure/repositories/UserRepository';
import { User } from '../../../domain/entities/User';
import { Email } from '../../../domain/value-objects/Email';
import { USER_ROLES } from '../../../shared/constants';

// Mock the UserRepository
jest.mock('../../../infrastructure/repositories/UserRepository');

describe('AuthService', () => {
  let authService: AuthService;
  let mockUserRepository: jest.Mocked<UserRepository>;

  beforeEach(() => {
    mockUserRepository = new UserRepository() as jest.Mocked<UserRepository>;
    authService = new AuthService(mockUserRepository);
  });

  describe('register', () => {
    const validRegisterData = {
      email: 'test@example.com',
      password: 'Password123!',
      firstName: 'John',
      lastName: 'Doe',
      phone: '+1234567890',
      role: USER_ROLES.USER,
    };

    it('should register a new user successfully', async () => {
      // Mock repository methods
      mockUserRepository.findByEmail.mockResolvedValue(null);
      mockUserRepository.findByPhone.mockResolvedValue(null);
      mockUserRepository.save.mockImplementation(async (user: User) => user);

      const result = await authService.register(validRegisterData);

      expect(result).toHaveProperty('user');
      expect(result).toHaveProperty('token');
      expect(result).toHaveProperty('refreshToken');
      expect(result.user.email.getValue()).toBe('test@example.com');
      expect(result.user.firstName).toBe('John');
      expect(result.user.lastName).toBe('Doe');
      expect(mockUserRepository.findByEmail).toHaveBeenCalledWith(expect.any(Email));
      expect(mockUserRepository.save).toHaveBeenCalled();
    });

    it('should throw error if email already exists', async () => {
      const existingUser = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'Existing',
        lastName: 'User',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findByEmail.mockResolvedValue(existingUser);

      await expect(authService.register(validRegisterData))
        .rejects
        .toThrow('User with this email already exists');
    });

    it('should throw error if phone already exists', async () => {
      const existingUser = new User({
        email: 'existing@example.com',
        password: 'Password123!',
        firstName: 'Existing',
        lastName: 'User',
        phone: '+1234567890',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findByEmail.mockResolvedValue(null);
      mockUserRepository.findByPhone.mockResolvedValue(existingUser);

      await expect(authService.register(validRegisterData))
        .rejects
        .toThrow('User with this phone number already exists');
    });
  });

  describe('login', () => {
    const validLoginData = {
      email: 'test@example.com',
      password: 'Password123!',
    };

    it('should login user with valid credentials', async () => {
      const user = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'John',
        lastName: 'Doe',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findByEmail.mockResolvedValue(user);

      const result = await authService.login(validLoginData);

      expect(result).toHaveProperty('user');
      expect(result).toHaveProperty('token');
      expect(result).toHaveProperty('refreshToken');
      expect(result.user.email.getValue()).toBe('test@example.com');
    });

    it('should throw error for non-existent user', async () => {
      mockUserRepository.findByEmail.mockResolvedValue(null);

      await expect(authService.login(validLoginData))
        .rejects
        .toThrow('Invalid email or password');
    });

    it('should throw error for inactive user', async () => {
      const inactiveUser = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'John',
        lastName: 'Doe',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: false,
      });

      mockUserRepository.findByEmail.mockResolvedValue(inactiveUser);

      await expect(authService.login(validLoginData))
        .rejects
        .toThrow('Account is deactivated');
    });

    it('should throw error for incorrect password', async () => {
      const user = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'John',
        lastName: 'Doe',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findByEmail.mockResolvedValue(user);

      await expect(authService.login({
        email: 'test@example.com',
        password: 'wrongpassword',
      })).rejects.toThrow('Invalid email or password');
    });
  });

  describe('changePassword', () => {
    it('should change password with valid current password', async () => {
      const user = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'John',
        lastName: 'Doe',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findById.mockResolvedValue(user);
      mockUserRepository.update.mockImplementation(async (updatedUser: User) => updatedUser);

      await authService.changePassword(
        user.id,
        'Password123!',
        'NewPassword123!'
      );

      expect(mockUserRepository.findById).toHaveBeenCalledWith(user.id);
      expect(mockUserRepository.update).toHaveBeenCalled();
    });

    it('should throw error for incorrect current password', async () => {
      const user = new User({
        email: 'test@example.com',
        password: 'Password123!',
        firstName: 'John',
        lastName: 'Doe',
        role: USER_ROLES.USER,
        isEmailVerified: true,
        isActive: true,
      });

      mockUserRepository.findById.mockResolvedValue(user);

      await expect(authService.changePassword(
        user.id,
        'wrongpassword',
        'NewPassword123!'
      )).rejects.toThrow('Current password is incorrect');
    });

    it('should throw error for non-existent user', async () => {
      mockUserRepository.findById.mockResolvedValue(null);

      await expect(authService.changePassword(
        'non-existent-id',
        'Password123!',
        'NewPassword123!'
      )).rejects.toThrow('User not found');
    });
  });
});
