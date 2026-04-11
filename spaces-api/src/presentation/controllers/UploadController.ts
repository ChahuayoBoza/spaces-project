import { Response, NextFunction } from 'express';
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import { v4 as uuidv4 } from 'uuid';
import { ResponseHelper } from '../../shared/utils/response';
import { FILE_UPLOAD } from '../../shared/constants';
import { RequestWithUser } from '../../shared/types';

const parkingUploadDir = path.join(process.cwd(), 'uploads', 'parking');

function ensureParkingUploadDir(): void {
  if (!fs.existsSync(parkingUploadDir)) {
    fs.mkdirSync(parkingUploadDir, { recursive: true });
  }
}

ensureParkingUploadDir();

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    ensureParkingUploadDir();
    cb(null, parkingUploadDir);
  },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    const safe = ['.jpg', '.jpeg', '.png', '.webp'].includes(ext) ? ext : '.jpg';
    cb(null, `${uuidv4()}${safe}`);
  },
});

const allowedMime = new Set<string>([...FILE_UPLOAD.ALLOWED_TYPES]);

const fileFilter: multer.Options['fileFilter'] = (_req, file, cb) => {
  if (allowedMime.has(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Tipo de imagen no permitido (JPEG, PNG, WebP)'));
  }
};

/** Multer middleware: campo `file`, una imagen por request. */
export const parkingImageUpload = multer({
  storage,
  limits: { fileSize: FILE_UPLOAD.MAX_SIZE },
  fileFilter,
});

type RequestWithFile = RequestWithUser & { file?: Express.Multer.File };

export class UploadController {
  uploadParkingImage = async (req: RequestWithUser, res: Response, next: NextFunction): Promise<void> => {
    try {
      const file = (req as RequestWithFile).file;
      if (!file) {
        ResponseHelper.badRequest(res, 'Archivo requerido (campo file)');
        return;
      }
      const rawProto = req.get('x-forwarded-proto') || req.protocol;
      const proto = rawProto.split(',')[0]!.trim();
      const host = req.get('host') || `localhost:${process.env.PORT || 3000}`;
      const url = `${proto}://${host}/uploads/parking/${file.filename}`;
      ResponseHelper.success(res, { url }, 'Imagen subida');
    } catch (error) {
      next(error);
    }
  };
}
