import { v4 as uuidv4 } from 'uuid';
import { Email } from '../value-objects/Email';
import { Password } from '../value-objects/Password';
import { USER_ROLES } from '../../shared/constants';

export interface UserProps {
  id?: string;
  email: string;
  password: string;
  firstName: string;
  lastName: string;
  phone?: string;
  role: string;
  isEmailVerified: boolean;
  isActive: boolean;
  profileImage?: string;
  createdAt?: Date;
  updatedAt?: Date;
}

export class User {
  private readonly _id: string;
  private readonly _email: Email;
  private readonly _password: Password;
  private _firstName: string;
  private _lastName: string;
  private _phone?: string;
  private readonly _role: string;
  private _isEmailVerified: boolean;
  private _isActive: boolean;
  private _profileImage?: string;
  private readonly _createdAt: Date;
  private _updatedAt: Date;

  constructor(props: UserProps) {
    this._id = props.id || uuidv4();
    this._email = new Email(props.email);
    this._password = new Password(props.password, !!props.id);
    this._firstName = this.validateName(props.firstName);
    this._lastName = this.validateName(props.lastName);
    this._phone = props.phone;
    this._role = this.validateRole(props.role);
    this._isEmailVerified = props.isEmailVerified || false;
    this._isActive = props.isActive !== undefined ? props.isActive : true;
    this._profileImage = props.profileImage;
    this._createdAt = props.createdAt || new Date();
    this._updatedAt = props.updatedAt || new Date();
  }

  private validateName(name: string): string {
    if (!name || name.trim().length < 2) {
      throw new Error('Name must be at least 2 characters long');
    }
    if (name.length > 50) {
      throw new Error('Name must be less than 50 characters');
    }
    if (!/^[a-zA-Z\s]+$/.test(name)) {
      throw new Error('Name can only contain letters and spaces');
    }
    return name.trim();
  }

  private validateRole(role: string): string {
    const validRoles = Object.values(USER_ROLES);
    if (!validRoles.includes(role as any)) {
      throw new Error(`Invalid role: ${role}. Valid roles are: ${validRoles.join(', ')}`);
    }
    return role;
  }

  // Getters
  get id(): string {
    return this._id;
  }

  get email(): Email {
    return this._email;
  }

  get password(): Password {
    return this._password;
  }

  get firstName(): string {
    return this._firstName;
  }

  get lastName(): string {
    return this._lastName;
  }

  get fullName(): string {
    return `${this._firstName} ${this._lastName}`;
  }

  get phone(): string | undefined {
    return this._phone;
  }

  get role(): string {
    return this._role;
  }

  get isEmailVerified(): boolean {
    return this._isEmailVerified;
  }

  get isActive(): boolean {
    return this._isActive;
  }

  get profileImage(): string | undefined {
    return this._profileImage;
  }

  get createdAt(): Date {
    return this._createdAt;
  }

  get updatedAt(): Date {
    return this._updatedAt;
  }

  // Business methods
  async verifyPassword(plainPassword: string): Promise<boolean> {
    return this._password.compare(plainPassword);
  }

  verifyEmail(): void {
    this._isEmailVerified = true;
    this._updatedAt = new Date();
  }

  activate(): void {
    this._isActive = true;
    this._updatedAt = new Date();
  }

  deactivate(): void {
    this._isActive = false;
    this._updatedAt = new Date();
  }

  updateProfile(data: {
    firstName?: string;
    lastName?: string;
    phone?: string;
    profileImage?: string;
  }): void {
    if (data.firstName) {
      this._firstName = this.validateName(data.firstName);
    }
    if (data.lastName) {
      this._lastName = this.validateName(data.lastName);
    }
    if (data.phone) {
      this._phone = data.phone;
    }
    if (data.profileImage) {
      this._profileImage = data.profileImage;
    }
    this._updatedAt = new Date();
  }

  isSpaceOwner(): boolean {
    return this._role === USER_ROLES.SPACE_OWNER;
  }

  isAdmin(): boolean {
    return this._role === USER_ROLES.ADMIN;
  }

  canManageParkingSpaces(): boolean {
    return this._role === USER_ROLES.SPACE_OWNER || this._role === USER_ROLES.ADMIN;
  }

  toJSON() {
    return {
      id: this._id,
      email: this._email.getValue(),
      firstName: this._firstName,
      lastName: this._lastName,
      fullName: this.fullName,
      phone: this._phone,
      role: this._role,
      isEmailVerified: this._isEmailVerified,
      isActive: this._isActive,
      profileImage: this._profileImage,
      createdAt: this._createdAt,
      updatedAt: this._updatedAt,
    };
  }
}
