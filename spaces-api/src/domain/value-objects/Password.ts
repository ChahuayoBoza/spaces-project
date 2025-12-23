import bcrypt from 'bcryptjs';

export class Password {
  private readonly hashedValue: string;

  constructor(password: string, isHashed: boolean = false) {
    if (isHashed) {
      this.hashedValue = password;
    } else {
      this.validate(password);
      this.hashedValue = this.hash(password);
    }
  }

  private validate(password: string): void {
    if (password.length < 8) {
      throw new Error('Password must be at least 8 characters long');
    }
    if (password.length > 128) {
      throw new Error('Password must be less than 128 characters');
    }
    if (!/(?=.*[a-z])/.test(password)) {
      throw new Error('Password must contain at least one lowercase letter');
    }
    if (!/(?=.*[A-Z])/.test(password)) {
      throw new Error('Password must contain at least one uppercase letter');
    }
    if (!/(?=.*\d)/.test(password)) {
      throw new Error('Password must contain at least one number');
    }
    if (!/(?=.*[@$!%*?&])/.test(password)) {
      throw new Error('Password must contain at least one special character');
    }
  }

  private hash(password: string): string {
    const saltRounds = 12;
    return bcrypt.hashSync(password, saltRounds);
  }

  async compare(plainPassword: string): Promise<boolean> {
    return bcrypt.compare(plainPassword, this.hashedValue);
  }

  getHashedValue(): string {
    return this.hashedValue;
  }

  equals(other: Password): boolean {
    return this.hashedValue === other.hashedValue;
  }
}
