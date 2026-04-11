import { v4 as uuidv4 } from 'uuid';
import { Location } from '../value-objects/Location';
import { Money } from '../value-objects/Money';
import { PARKING_SPACE_STATUS, PARKING_SPACE_TYPES } from '../../shared/constants';

export interface ParkingSpaceProps {
  id?: string;
  ownerId: string;
  title: string;
  description?: string;
  type: string;
  capacity: number; // Número de motos que puede alojar
  dimensions: {
    length: number; // en metros
    width: number;  // en metros
    height?: number; // en metros (opcional)
  };
  pricePerHour: number;
  pricePerDay: number;
  pricePerWeek: number;
  pricePerMonth: number;
  currency: string;
  features: string[];
  images: string[];
  location: {
    latitude: number;
    longitude: number;
    address?: string;
    city?: string;
    country?: string;
    district?: string;
  };
  status: string;
  isAvailable: boolean;
  rules?: string; // Reglas del espacio
  accessInstructions?: string; // Instrucciones de acceso
  createdAt?: Date;
  updatedAt?: Date;
}

export class ParkingSpace {
  private readonly _id: string;
  private readonly _ownerId: string;
  private _title: string;
  private _description?: string;
  private _type: string;
  private _capacity: number;
  private _dimensions: {
    length: number;
    width: number;
    height?: number;
  };
  private _pricePerHour: Money;
  private _pricePerDay: Money;
  private _pricePerWeek: Money;
  private _pricePerMonth: Money;
  private _features: string[];
  private _images: string[];
  private _location: Location;
  private _status: string;
  private _isAvailable: boolean;
  private _rules?: string;
  private _accessInstructions?: string;
  private readonly _createdAt: Date;
  private _updatedAt: Date;

  constructor(props: ParkingSpaceProps) {
    this._id = props.id || uuidv4();
    this._ownerId = props.ownerId;
    this._title = this.validateTitle(props.title);
    this._description = props.description;
    this._type = this.validateType(props.type);
    this._capacity = this.validateCapacity(props.capacity);
    this._dimensions = this.validateDimensions(props.dimensions);
    this._pricePerHour = new Money(props.pricePerHour, props.currency);
    this._pricePerDay = new Money(props.pricePerDay, props.currency);
    this._pricePerWeek = new Money(props.pricePerWeek, props.currency);
    this._pricePerMonth = new Money(props.pricePerMonth, props.currency);
    this._features = props.features || [];
    this._images = props.images || [];
    this._location = new Location(
      props.location.latitude,
      props.location.longitude,
      props.location.address,
      props.location.city,
      props.location.country,
      props.location.district
    );
    this._status = this.validateStatus(props.status);
    this._isAvailable = props.isAvailable ?? true;
    this._rules = props.rules;
    this._accessInstructions = props.accessInstructions;
    this._createdAt = props.createdAt || new Date();
    this._updatedAt = props.updatedAt || new Date();
  }

  private validateTitle(title: string): string {
    if (!title || title.trim().length < 5) {
      throw new Error('Title must be at least 5 characters long');
    }
    if (title.length > 100) {
      throw new Error('Title must be less than 100 characters');
    }
    return title.trim();
  }

  private validateType(type: string): string {
    const validTypes = Object.values(PARKING_SPACE_TYPES);
    if (!validTypes.includes(type as any)) {
      throw new Error(`Invalid parking space type: ${type}`);
    }
    return type;
  }

  private validateCapacity(capacity: number): number {
    if (capacity < 1 || capacity > 10) {
      throw new Error('Capacity must be between 1 and 10');
    }
    return capacity;
  }

  private validateDimensions(dimensions: { length: number; width: number; height?: number }): { length: number; width: number; height?: number } {
    if (dimensions.length < 1 || dimensions.length > 20) {
      throw new Error('Length must be between 1 and 20 meters');
    }
    if (dimensions.width < 1 || dimensions.width > 20) {
      throw new Error('Width must be between 1 and 20 meters');
    }
    if (dimensions.height && (dimensions.height < 1 || dimensions.height > 5)) {
      throw new Error('Height must be between 1 and 5 meters');
    }
    return dimensions;
  }

  private validateStatus(status: string): string {
    const validStatuses = Object.values(PARKING_SPACE_STATUS);
    if (!validStatuses.includes(status as any)) {
      throw new Error(`Invalid status: ${status}`);
    }
    return status;
  }

  // Getters
  get id(): string {
    return this._id;
  }

  get ownerId(): string {
    return this._ownerId;
  }

  get title(): string {
    return this._title;
  }

  get description(): string | undefined {
    return this._description;
  }

  get type(): string {
    return this._type;
  }

  get capacity(): number {
    return this._capacity;
  }

  get dimensions(): { length: number; width: number; height?: number } {
    return { ...this._dimensions };
  }

  get pricePerHour(): Money {
    return this._pricePerHour;
  }

  get pricePerDay(): Money {
    return this._pricePerDay;
  }

  get pricePerWeek(): Money {
    return this._pricePerWeek;
  }

  get pricePerMonth(): Money {
    return this._pricePerMonth;
  }

  get currency(): string {
    return this._pricePerDay.getCurrency();
  }

  get features(): string[] {
    return [...this._features];
  }

  get images(): string[] {
    return [...this._images];
  }

  get location(): Location {
    return this._location;
  }

  get status(): string {
    return this._status;
  }

  get isAvailable(): boolean {
    return this._isAvailable;
  }

  get rules(): string | undefined {
    return this._rules;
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
  updateTitle(title: string): void {
    this._title = this.validateTitle(title);
    this._updatedAt = new Date();
  }

  updateType(type: string): void {
    this._type = this.validateType(type);
    this._updatedAt = new Date();
  }

  updateCapacity(capacity: number): void {
    this._capacity = this.validateCapacity(capacity);
    this._updatedAt = new Date();
  }

  updateDimensions(dimensions: { length: number; width: number; height?: number }): void {
    this._dimensions = this.validateDimensions(dimensions);
    this._updatedAt = new Date();
  }

  /**
   * Actualiza precios y/o moneda. Si solo cambia la moneda, reescribe todos los montos con la misma cifra.
   */
  updatePricing(partial: {
    pricePerHour?: number;
    pricePerDay?: number;
    pricePerWeek?: number;
    pricePerMonth?: number;
    currency?: string;
  }): void {
    const currency =
      partial.currency?.toUpperCase() ??
      this._pricePerHour.getCurrency();
    if (partial.pricePerHour !== undefined) {
      this._pricePerHour = new Money(partial.pricePerHour, currency);
    } else if (partial.currency !== undefined) {
      this._pricePerHour = new Money(this._pricePerHour.getAmount(), currency);
    }
    if (partial.pricePerDay !== undefined) {
      this._pricePerDay = new Money(partial.pricePerDay, currency);
    } else if (partial.currency !== undefined) {
      this._pricePerDay = new Money(this._pricePerDay.getAmount(), currency);
    }
    if (partial.pricePerWeek !== undefined) {
      this._pricePerWeek = new Money(partial.pricePerWeek, currency);
    } else if (partial.currency !== undefined) {
      this._pricePerWeek = new Money(this._pricePerWeek.getAmount(), currency);
    }
    if (partial.pricePerMonth !== undefined) {
      this._pricePerMonth = new Money(partial.pricePerMonth, currency);
    } else if (partial.currency !== undefined) {
      this._pricePerMonth = new Money(this._pricePerMonth.getAmount(), currency);
    }
    this._updatedAt = new Date();
  }

  replaceLocation(props: {
    latitude: number;
    longitude: number;
    address?: string;
    city?: string;
    country?: string;
    district?: string;
  }): void {
    this._location = new Location(
      props.latitude,
      props.longitude,
      props.address,
      props.city,
      props.country,
      props.district
    );
    this._updatedAt = new Date();
  }

  setImages(urls: string[]): void {
    this._images = urls.map(u => u.trim()).filter(u => u.length > 0);
    this._updatedAt = new Date();
  }

  setFeatures(features: string[]): void {
    this._features = [...new Set(features.map(f => f.trim()).filter(f => f.length > 0))];
    this._updatedAt = new Date();
  }

  updateDescription(description: string | undefined): void {
    if (description != null && description.length > 1000) {
      throw new Error('Description must be less than 1000 characters');
    }
    this._description = description;
    this._updatedAt = new Date();
  }

  addFeature(feature: string): void {
    if (!feature || feature.trim().length === 0) {
      throw new Error('Feature cannot be empty');
    }
    if (!this._features.includes(feature.trim())) {
      this._features.push(feature.trim());
      this._updatedAt = new Date();
    }
  }

  removeFeature(feature: string): void {
    const index = this._features.indexOf(feature);
    if (index > -1) {
      this._features.splice(index, 1);
      this._updatedAt = new Date();
    }
  }

  addImage(imageUrl: string): void {
    if (!imageUrl || imageUrl.trim().length === 0) {
      throw new Error('Image URL cannot be empty');
    }
    if (!this._images.includes(imageUrl.trim())) {
      this._images.push(imageUrl.trim());
      this._updatedAt = new Date();
    }
  }

  removeImage(imageUrl: string): void {
    const index = this._images.indexOf(imageUrl);
    if (index > -1) {
      this._images.splice(index, 1);
      this._updatedAt = new Date();
    }
  }

  setStatus(status: string): void {
    this._status = this.validateStatus(status);
    this._isAvailable = status === PARKING_SPACE_STATUS.AVAILABLE;
    this._updatedAt = new Date();
  }

  makeAvailable(): void {
    this._status = PARKING_SPACE_STATUS.AVAILABLE;
    this._isAvailable = true;
    this._updatedAt = new Date();
  }

  makeUnavailable(): void {
    this._status = PARKING_SPACE_STATUS.UNAVAILABLE;
    this._isAvailable = false;
    this._updatedAt = new Date();
  }

  occupy(): void {
    this._status = PARKING_SPACE_STATUS.OCCUPIED;
    this._isAvailable = false;
    this._updatedAt = new Date();
  }

  updateRules(rules: string): void {
    if (rules && rules.length > 500) {
      throw new Error('Rules must be less than 500 characters');
    }
    this._rules = rules;
    this._updatedAt = new Date();
  }

  updateAccessInstructions(instructions: string): void {
    if (instructions && instructions.length > 500) {
      throw new Error('Access instructions must be less than 500 characters');
    }
    this._accessInstructions = instructions;
    this._updatedAt = new Date();
  }

  calculateDistanceFrom(location: Location): number {
    return this._location.calculateDistance(location);
  }

  calculatePriceForPeriod(period: 'hour' | 'day' | 'week' | 'month', quantity: number): Money {
    if (quantity <= 0) {
      throw new Error('Quantity must be greater than 0');
    }

    let basePrice: Money;
    switch (period) {
      case 'hour':
        basePrice = this._pricePerHour;
        break;
      case 'day':
        basePrice = this._pricePerDay;
        break;
      case 'week':
        basePrice = this._pricePerWeek;
        break;
      case 'month':
        basePrice = this._pricePerMonth;
        break;
      default:
        throw new Error('Invalid period');
    }

    return basePrice.multiply(quantity);
  }

  getArea(): number {
    return this._dimensions.length * this._dimensions.width;
  }

  canAccommodateMotorcycle(length: number, width: number): boolean {
    return length <= this._dimensions.length && width <= this._dimensions.width;
  }

  toJSON() {
    return {
      id: this._id,
      ownerId: this._ownerId,
      title: this._title,
      description: this._description,
      type: this._type,
      capacity: this._capacity,
      dimensions: this._dimensions,
      pricePerHour: this._pricePerHour.toJSON(),
      pricePerDay: this._pricePerDay.toJSON(),
      pricePerWeek: this._pricePerWeek.toJSON(),
      pricePerMonth: this._pricePerMonth.toJSON(),
      features: this._features,
      images: this._images,
      location: this._location.toJSON(),
      status: this._status,
      isAvailable: this._isAvailable,
      rules: this._rules,
      accessInstructions: this._accessInstructions,
      createdAt: this._createdAt,
      updatedAt: this._updatedAt,
    };
  }
}
