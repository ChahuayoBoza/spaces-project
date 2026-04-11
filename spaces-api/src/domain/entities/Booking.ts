import { v4 as uuidv4 } from 'uuid';
import { Money } from '../value-objects/Money';
import { BOOKING_STATUS } from '../../shared/constants';

export interface BookingProps {
  id?: string;
  userId: string; // Motociclista que reserva
  parkingSpaceId: string; // Espacio que se reserva
  startDate: Date;
  endDate: Date;
  totalDays: number;
  pricePerDay: number;
  currency: string;
  totalPrice: number;
  status: string;
  notes?: string;
  motorcycleInfo?: {
    brand: string;
    model: string;
    licensePlate: string;
    color: string;
  };
  accessInstructions?: string;
  createdAt?: Date;
  updatedAt?: Date;
}

/** Solo repositorio: al leer de BD no aplicar reglas de “nueva reserva” (fechas pasadas, etc.). */
export interface BookingRehydrateOptions {
  skipDateValidation?: boolean;
}

export class Booking {
  private readonly _id: string;
  private readonly _userId: string;
  private readonly _parkingSpaceId: string;
  private readonly _startDate: Date;
  private readonly _endDate: Date;
  private readonly _totalDays: number;
  private readonly _pricePerDay: Money;
  private readonly _totalPrice: Money;
  private _status: string;
  private _notes?: string;
  private _motorcycleInfo?: {
    brand: string;
    model: string;
    licensePlate: string;
    color: string;
  };
  private _accessInstructions?: string;
  private readonly _createdAt: Date;
  private _updatedAt: Date;

  constructor(props: BookingProps, options: BookingRehydrateOptions = {}) {
    this._id = props.id || uuidv4();
    this._userId = props.userId;
    this._parkingSpaceId = props.parkingSpaceId;
    if (options.skipDateValidation) {
      this._startDate = props.startDate;
      this._endDate = props.endDate;
      this._totalDays = props.totalDays;
    } else {
      this._startDate = this.validateStartDate(props.startDate);
      this._endDate = this.validateEndDate(props.endDate, props.startDate);
      this._totalDays = this.calculateTotalDays(props.startDate, props.endDate);
    }
    this._pricePerDay = new Money(props.pricePerDay, props.currency);
    this._totalPrice = new Money(props.totalPrice, props.currency);
    this._status = this.validateStatus(props.status);
    this._notes = props.notes;
    this._motorcycleInfo = props.motorcycleInfo;
    this._accessInstructions = props.accessInstructions;
    this._createdAt = props.createdAt || new Date();
    this._updatedAt = props.updatedAt || new Date();
  }

  private validateStartDate(startDate: Date): Date {
    const now = new Date();
    now.setHours(0, 0, 0, 0);
    
    if (startDate < now) {
      throw new Error('Start date cannot be in the past');
    }
    return startDate;
  }

  private validateEndDate(endDate: Date, startDate: Date): Date {
    if (endDate <= startDate) {
      throw new Error('End time must be after start time');
    }
    
    const maxDays = 30; // Maximum rental period
    const diffTime = endDate.getTime() - startDate.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    
    if (diffDays > maxDays) {
      throw new Error(`Maximum rental period is ${maxDays} days`);
    }
    
    return endDate;
  }

  private calculateTotalDays(startDate: Date, endDate: Date): number {
    const diffTime = endDate.getTime() - startDate.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  private validateStatus(status: string): string {
    const validStatuses = Object.values(BOOKING_STATUS);
    if (!validStatuses.includes(status as any)) {
      throw new Error(`Invalid booking status: ${status}`);
    }
    return status;
  }

  // Getters
  get id(): string {
    return this._id;
  }

  get userId(): string {
    return this._userId;
  }

  get parkingSpaceId(): string {
    return this._parkingSpaceId;
  }

  get startDate(): Date {
    return this._startDate;
  }

  get endDate(): Date {
    return this._endDate;
  }

  get totalDays(): number {
    return this._totalDays;
  }

  get pricePerDay(): Money {
    return this._pricePerDay;
  }

  get totalPrice(): Money {
    return this._totalPrice;
  }

  get status(): string {
    return this._status;
  }

  get notes(): string | undefined {
    return this._notes;
  }

  get motorcycleInfo(): { brand: string; model: string; licensePlate: string; color: string } | undefined {
    return this._motorcycleInfo;
  }

  get accessInstructions(): string | undefined {
    return this._accessInstructions;
  }

  get createdAt(): Date {
    return this._createdAt;
  }

  get updatedAt(): Date {
    return this._updatedAt;
  }

  // Business methods
  confirm(): void {
    if (this._status !== BOOKING_STATUS.PENDING) {
      throw new Error('Only pending bookings can be confirmed');
    }
    this._status = BOOKING_STATUS.CONFIRMED;
    this._updatedAt = new Date();
  }

  start(): void {
    if (this._status !== BOOKING_STATUS.CONFIRMED) {
      throw new Error('Only confirmed bookings can be started');
    }
    this._status = BOOKING_STATUS.ACTIVE;
    this._updatedAt = new Date();
  }

  complete(): void {
    if (this._status !== BOOKING_STATUS.ACTIVE) {
      throw new Error('Only active bookings can be completed');
    }
    this._status = BOOKING_STATUS.COMPLETED;
    this._updatedAt = new Date();
  }

  cancel(reason?: string): void {
    if (this._status === BOOKING_STATUS.COMPLETED) {
      throw new Error('Completed bookings cannot be cancelled');
    }
    if (this._status === BOOKING_STATUS.CANCELLED) {
      throw new Error('Booking is already cancelled');
    }
    
    this._status = BOOKING_STATUS.CANCELLED;
    if (reason) {
      this._notes = this._notes ? `${this._notes}\nCancellation reason: ${reason}` : `Cancellation reason: ${reason}`;
    }
    this._updatedAt = new Date();
  }

  updateNotes(notes: string): void {
    if (notes && notes.length > 500) {
      throw new Error('Notes must be less than 500 characters');
    }
    this._notes = notes;
    this._updatedAt = new Date();
  }

  updateMotorcycleInfo(info: { brand: string; model: string; licensePlate: string; color: string }): void {
    if (!info.brand || !info.model || !info.licensePlate || !info.color) {
      throw new Error('All motorcycle information fields are required');
    }
    this._motorcycleInfo = info;
    this._updatedAt = new Date();
  }

  updateAccessInstructions(instructions: string): void {
    this._accessInstructions = instructions;
    this._updatedAt = new Date();
  }

  isActive(): boolean {
    return this._status === BOOKING_STATUS.ACTIVE;
  }

  isCompleted(): boolean {
    return this._status === BOOKING_STATUS.COMPLETED;
  }

  isCancelled(): boolean {
    return this._status === BOOKING_STATUS.CANCELLED;
  }

  isPending(): boolean {
    return this._status === BOOKING_STATUS.PENDING;
  }

  isConfirmed(): boolean {
    return this._status === BOOKING_STATUS.CONFIRMED;
  }

  canBeCancelled(): boolean {
    return this._status === BOOKING_STATUS.PENDING || this._status === BOOKING_STATUS.CONFIRMED;
  }

  isOverdue(): boolean {
    if (!this.isActive()) {
      return false;
    }
    return new Date() > this._endDate;
  }

  getDaysRemaining(): number {
    if (!this.isActive()) {
      return 0;
    }
    const now = new Date();
    const diffTime = this._endDate.getTime() - now.getTime();
    return Math.max(0, Math.ceil(diffTime / (1000 * 60 * 60 * 24)));
  }

  toJSON() {
    return {
      id: this._id,
      userId: this._userId,
      parkingSpaceId: this._parkingSpaceId,
      startDate: this._startDate,
      endDate: this._endDate,
      totalDays: this._totalDays,
      pricePerDay: this._pricePerDay.toJSON(),
      totalPrice: this._totalPrice.toJSON(),
      status: this._status,
      notes: this._notes,
      motorcycleInfo: this._motorcycleInfo,
      accessInstructions: this._accessInstructions,
      createdAt: this._createdAt,
      updatedAt: this._updatedAt,
    };
  }
}
