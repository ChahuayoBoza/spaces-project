-- Insertar un espacio manualmente (PostgreSQL), mismo usuario propietario.
-- Cambia el UUID de owner_id si usas otro usuario.
--
--   psql -h localhost -U postgres -d moto_rental -f scripts/manual-parking-spaces.sql
--
-- Si `status` en tu BD es enum antiguo, solo usa: available | rented | maintenance | unavailable

INSERT INTO parking_spaces (
  owner_id,
  title,
  description,
  type,
  capacity,
  length,
  width,
  height,
  price_per_hour,
  price_per_day,
  price_per_week,
  price_per_month,
  currency,
  features,
  images,
  latitude,
  longitude,
  address,
  city,
  district,
  country,
  status,
  is_available,
  rules,
  access_instructions,
  created_at,
  updated_at
) VALUES (
  'b831e9dc-451f-473f-9af3-ef84ba0b910d',
  'Espacio dentro de rejas - Comas (SQL)',
  'El espacio está dentro de la propiedad, cuenta con cámaras para seguridad.',
  'secure',
  1,
  2.50,
  1.20,
  NULL,
  2.00,
  8.00,
  30.00,
  100.00,
  'PEN',
  '[]',
  '["http://10.0.2.2:3000/uploads/parking/cedd14d4-0b1f-4abb-b9e9-9246c2ade0d6.jpg","http://10.0.2.2:3000/uploads/parking/015916d9-8c13-4c4b-a17a-323494cd6ee2.jpg","http://10.0.2.2:3000/uploads/parking/119d6e3f-1388-4220-a4c5-ec9c361d119f.jpg"]',
  -11.94783270,
  -77.06433560,
  'Calle Baquíjano y Carrillo',
  'Lima',
  'Comas',
  'Perú',
  'available',
  true,
  'Ingresar con la cabeza descubierta',
  NULL,
  NOW(),
  NOW()
);
