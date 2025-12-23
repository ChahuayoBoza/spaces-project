import axios from 'axios';
import { Location } from '../../domain/value-objects/Location';
import * as geoip from 'geoip-lite';

export interface GeocodingResult {
  latitude: number;
  longitude: number;
  address: string;
  city: string;
  country: string;
}

export class GeocodingService {
  private readonly nominatimUrl = 'https://nominatim.openstreetmap.org/search';
  private readonly userAgent = 'ParkingSpaceAPI/1.0';

  /**
   * Detects the country from an IP address
   * @param ip - The IP address to analyze
   * @returns Country code (e.g., 'PE', 'ES', 'US') or null if not found
   */
  private detectCountryByIP(ip: string): string | null {
    try {
      // Handle localhost and private IPs
      if (ip === '127.0.0.1' || ip === '::1' || ip.startsWith('192.168.') || ip.startsWith('10.')) {
        return null; // Default to global search for local IPs
      }

      const geo = geoip.lookup(ip);
      return geo?.country || null;
    } catch (error) {
      console.error('Error detecting country by IP:', error);
      return null;
    }
  }

  /**
   * Gets country name from country code
   * @param countryCode - Two-letter country code
   * @returns Country name or null
   */
  private getCountryName(countryCode: string): string | null {
    const countryMap: Record<string, string> = {
      'PE': 'Perú',
      'ES': 'España',
      'MX': 'México',
      'AR': 'Argentina',
      'CO': 'Colombia',
      'CL': 'Chile',
      'US': 'Estados Unidos',
      'FR': 'Francia',
      'DE': 'Alemania',
      'IT': 'Italia',
      'GB': 'Reino Unido',
    };
    return countryMap[countryCode] || null;
  }

  /**
   * Converts an address string to coordinates using OpenStreetMap Nominatim
   * @param address - The address to geocode (e.g., "Calle Mayor 123, Madrid")
   * @param userIP - The user's IP address for country detection (optional)
   * @returns Promise<GeocodingResult | null>
   */
  async geocodeAddress(address: string, userIP?: string): Promise<GeocodingResult | null> {
    try {
      // Detect user's country from IP
      let countryCode = '';
      let countryName = '';
      
      if (userIP) {
        const detectedCountry = this.detectCountryByIP(userIP);
        if (detectedCountry) {
          countryCode = detectedCountry;
          countryName = this.getCountryName(detectedCountry) || '';
        }
      }

      // Build search query with country context
      let searchQuery = address;
      if (countryName && !address.toLowerCase().includes(countryName.toLowerCase())) {
        searchQuery = `${address}, ${countryName}`;
      }

      const response = await axios.get(this.nominatimUrl, {
        params: {
          q: searchQuery,
          format: 'json',
          limit: 1,
          addressdetails: 1,
          countrycodes: countryCode || '', // Search in specific country if detected
        },
        headers: {
          'User-Agent': this.userAgent,
        },
        timeout: 10000, // 10 seconds timeout
      });

      if (!response.data || response.data.length === 0) {
        return null;
      }

      const result = response.data[0];
      
      return {
        latitude: Number.parseFloat(result.lat),
        longitude: Number.parseFloat(result.lon),
        address: result.display_name,
        city: result.address?.city || result.address?.town || result.address?.village || '',
        country: result.address?.country || '',
      };
    } catch (error) {
      console.error('Geocoding error:', error);
      return null;
    }
  }

  /**
   * Converts coordinates to a readable address (reverse geocoding)
   * @param latitude - The latitude
   * @param longitude - The longitude
   * @returns Promise<string | null>
   */
  async reverseGeocode(latitude: number, longitude: number): Promise<string | null> {
    try {
      const response = await axios.get('https://nominatim.openstreetmap.org/reverse', {
        params: {
          lat: latitude,
          lon: longitude,
          format: 'json',
          addressdetails: 1,
        },
        headers: {
          'User-Agent': this.userAgent,
        },
        timeout: 10000,
      });

      if (!response.data?.display_name) {
        return null;
      }

      return response.data.display_name;
    } catch (error) {
      console.error('Reverse geocoding error:', error);
      return null;
    }
  }

  /**
   * Creates a Location object from geocoding result
   * @param geocodingResult - The geocoding result
   * @returns Location object
   */
  createLocationFromGeocoding(geocodingResult: GeocodingResult): Location {
    return new Location(
      geocodingResult.latitude,
      geocodingResult.longitude,
      geocodingResult.address,
      geocodingResult.city,
      geocodingResult.country
    );
  }
}
