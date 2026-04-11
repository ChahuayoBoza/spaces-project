import { Request, Response, NextFunction } from 'express';
import axios from 'axios';
import { ResponseHelper } from '../../shared/utils/response';
import logger from '../../shared/utils/logger';

export interface AddressSuggestionDto {
  label: string;
  latitude: number;
  longitude: number;
  address: string;
  city: string;
  country: string;
  district: string;
}

/**
 * Autocompletado de direcciones vía Photon (datos OpenStreetMap).
 * Documentación: https://photon.komoot.io/
 */
export class GeocodingController {
  private readonly photonUrl = 'https://photon.komoot.io/api/';

  public suggest = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const raw = (req.query['q'] as string | undefined)?.trim() ?? '';
      if (raw.length < 3) {
        ResponseHelper.success(res, [], 'Escribe al menos 3 caracteres');
        return;
      }

      const limit = Math.min(
        Math.max(parseInt(String(req.query['limit'] ?? '8'), 10) || 8, 1),
        15,
      );

      const { data } = await axios.get(this.photonUrl, {
        params: { q: raw, limit },
        timeout: 10000,
        headers: {
          'User-Agent': 'MotoParkingSpacesAPI/1.0 (contact: dev@local)',
        },
      });

      const features = Array.isArray(data?.features) ? data.features : [];
      const suggestions: AddressSuggestionDto[] = features
        .map((f: any) => {
          const coords = f?.geometry?.coordinates;
          if (!coords || coords.length < 2) {
            return null;
          }
          const lon = Number.parseFloat(String(coords[0]));
          const lat = Number.parseFloat(String(coords[1]));
          if (!Number.isFinite(lat) || !Number.isFinite(lon)) {
            return null;
          }

          const p = f.properties ?? {};
          const streetPart = [p.housenumber, p.street].filter(Boolean).join(' ').trim();
          const address =
            streetPart ||
            (typeof p.name === 'string' ? p.name : '') ||
            raw;
          const city =
            p.city || p.town || p.village || p.county || '';
          const country = typeof p.country === 'string' ? p.country : '';
          const district = p.district || p.suburb || p.neighbourhood || '';

          const label = [address, city, country].filter(Boolean).join(', ');

          return {
            label: label || `${lat}, ${lon}`,
            latitude: lat,
            longitude: lon,
            address,
            city,
            country,
            district,
          } as AddressSuggestionDto;
        })
        .filter(
          (x: AddressSuggestionDto | null): x is AddressSuggestionDto =>
            x !== null,
        );

      ResponseHelper.success(res, suggestions, 'Suggestions retrieved');
    } catch (error) {
      logger.error('Photon suggest error:', error);
      next(error);
    }
  };
}
