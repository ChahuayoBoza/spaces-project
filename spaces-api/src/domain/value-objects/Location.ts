export class Location {
  private readonly latitude: number;
  private readonly longitude: number;
  private readonly address?: string;
  private readonly city?: string;
  private readonly country?: string;
  private readonly district?: string;

  constructor(
    latitude: number,
    longitude: number,
    address?: string,
    city?: string,
    country?: string,
    district?: string
  ) {
    this.validateCoordinates(latitude, longitude);
    this.latitude = latitude;
    this.longitude = longitude;
    this.address = address;
    this.city = city;
    this.country = country;
    this.district = district;
  }

  private validateCoordinates(latitude: number, longitude: number): void {
    if (latitude < -90 || latitude > 90) {
      throw new Error('Latitude must be between -90 and 90 degrees');
    }
    if (longitude < -180 || longitude > 180) {
      throw new Error('Longitude must be between -180 and 180 degrees');
    }
  }

  getLatitude(): number {
    return this.latitude;
  }

  getLongitude(): number {
    return this.longitude;
  }

  getAddress(): string | undefined {
    return this.address;
  }

  getCity(): string | undefined {
    return this.city;
  }

  getCountry(): string | undefined {
    return this.country;
  }

  getDistrict(): string | undefined {
    return this.district;
  }

  // Calculate distance between two locations using Haversine formula
  calculateDistance(other: Location): number {
    const R = 6371; // Earth's radius in kilometers
    const dLat = this.toRadians(other.latitude - this.latitude);
    const dLon = this.toRadians(other.longitude - this.longitude);
    
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(this.toRadians(this.latitude)) *
        Math.cos(this.toRadians(other.latitude)) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  private toRadians(degrees: number): number {
    return degrees * (Math.PI / 180);
  }

  equals(other: Location): boolean {
    return (
      this.latitude === other.latitude &&
      this.longitude === other.longitude
    );
  }

  toJSON() {
    return {
      latitude: this.latitude,
      longitude: this.longitude,
      address: this.address,
      city: this.city,
      country: this.country,
      district: this.district,
    };
  }
}
