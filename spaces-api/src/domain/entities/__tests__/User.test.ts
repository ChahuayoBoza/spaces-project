import { User } from '../User';
import { Email } from '../../value-objects/Email';
import { USER_ROLES } from '../../../shared/constants';

describe('User Entity', () => {
  const validUserData = {
    email: 'test@example.com',
    password: 'Password123!',
    firstName: 'John',
    lastName: 'Doe',
    phone: '+1234567890',
    role: USER_ROLES.USER,
    isEmailVerified: false,
    isActive: true,
  };

  describe('Constructor', () => {
    it('should create a user with valid data', () => {
      const user = new User(validUserData);
      
      expect(user.email).toBeInstanceOf(Email);
      expect(user.email.getValue()).toBe('test@example.com');
      expect(user.firstName).toBe('John');
      expect(user.lastName).toBe('Doe');
      expect(user.fullName).toBe('John Doe');
      expect(user.role).toBe(USER_ROLES.USER);
      expect(user.isEmailVerified).toBe(false);
      expect(user.isActive).toBe(true);
    });

    it('should generate a UUID if no id is provided', () => {
      const user = new User(validUserData);
      expect(user.id).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i);
    });

    it('should use provided id if given', () => {
      const customId = 'custom-uuid-123';
      const user = new User({ ...validUserData, id: customId });
      expect(user.id).toBe(customId);
    });

    it('should throw error for invalid email', () => {
      expect(() => {
        new User({ ...validUserData, email: 'invalid-email' });
      }).toThrow('Invalid email format');
    });

    it('should throw error for weak password', () => {
      expect(() => {
        new User({ ...validUserData, password: 'weak' });
      }).toThrow('Password must be at least 8 characters long');
    });

    it('should throw error for invalid role', () => {
      expect(() => {
        new User({ ...validUserData, role: 'invalid-role' });
      }).toThrow('Invalid role: invalid-role');
    });

    it('should throw error for short first name', () => {
      expect(() => {
        new User({ ...validUserData, firstName: 'A' });
      }).toThrow('Name must be at least 2 characters long');
    });

    it('should throw error for invalid characters in name', () => {
      expect(() => {
        new User({ ...validUserData, firstName: 'John123' });
      }).toThrow('Name can only contain letters and spaces');
    });
  });

  describe('Business Methods', () => {
    let user: User;

    beforeEach(() => {
      user = new User(validUserData);
    });

    it('should verify correct password', async () => {
      const isValid = await user.verifyPassword('Password123!');
      expect(isValid).toBe(true);
    });

    it('should reject incorrect password', async () => {
      const isValid = await user.verifyPassword('wrongpassword');
      expect(isValid).toBe(false);
    });

    it('should verify email', () => {
      expect(user.isEmailVerified).toBe(false);
      user.verifyEmail();
      expect(user.isEmailVerified).toBe(true);
    });

    it('should activate user', () => {
      const inactiveUser = new User({ ...validUserData, isActive: false });
      expect(inactiveUser.isActive).toBe(false);
      inactiveUser.activate();
      expect(inactiveUser.isActive).toBe(true);
    });

    it('should deactivate user', () => {
      expect(user.isActive).toBe(true);
      user.deactivate();
      expect(user.isActive).toBe(false);
    });

    it('should update profile', () => {
      const updateData = {
        firstName: 'Jane',
        lastName: 'Smith',
        phone: '+0987654321',
      };
      
      user.updateProfile(updateData);
      
      expect(user.firstName).toBe('Jane');
      expect(user.lastName).toBe('Smith');
      expect(user.phone).toBe('+0987654321');
    });

    it('should check if user is owner', () => {
      const owner = new User({ ...validUserData, role: USER_ROLES.OWNER });
      expect(owner.isOwner()).toBe(true);
      expect(user.isOwner()).toBe(false);
    });

    it('should check if user is admin', () => {
      const admin = new User({ ...validUserData, role: USER_ROLES.ADMIN });
      expect(admin.isAdmin()).toBe(true);
      expect(user.isAdmin()).toBe(false);
    });

    it('should check if user can manage motorcycles', () => {
      const owner = new User({ ...validUserData, role: USER_ROLES.OWNER });
      const admin = new User({ ...validUserData, role: USER_ROLES.ADMIN });
      
      expect(owner.canManageMotorcycles()).toBe(true);
      expect(admin.canManageMotorcycles()).toBe(true);
      expect(user.canManageMotorcycles()).toBe(false);
    });
  });

  describe('toJSON', () => {
    it('should return user data without password', () => {
      const user = new User(validUserData);
      const json = user.toJSON();
      
      expect(json).toHaveProperty('id');
      expect(json).toHaveProperty('email', 'test@example.com');
      expect(json).toHaveProperty('firstName', 'John');
      expect(json).toHaveProperty('lastName', 'Doe');
      expect(json).toHaveProperty('fullName', 'John Doe');
      expect(json).toHaveProperty('role', USER_ROLES.USER);
      expect(json).not.toHaveProperty('password');
    });
  });
});
