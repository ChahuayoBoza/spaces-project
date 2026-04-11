/**
 * Inserta filas en `parking_spaces` con el mismo propietario (owner_id).
 *
 * Uso (desde la raíz del repo spaces-api):
 *   node scripts/seed-parking-spaces-manual.js
 *
 * Opcional en .env:
 *   SEED_OWNER_ID=b831e9dc-451f-473f-9af3-ef84ba0b910d
 *
 * Edita el array SPACES abajo para añadir más espacios.
 *
 * Importante: cada vez que ejecutas el script se insertan TODAS las filas de SPACES
 * de nuevo (nuevos UUID). No borra datos previos → si lo corres dos veces, duplicas títulos.
 */
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const knex = require('knex');
const knexConfig = require('../knexfile.js');

const OWNER_ID =
  process.env.SEED_OWNER_ID || 'b831e9dc-451f-473f-9af3-ef84ba0b910d';

/** @type {import('knex').Knex} */
const db = knex(knexConfig.development);

/**
 * Plantilla basada en tu fila (precios, moneda, tipo, etc.).
 * `images`: array de URLs absolutas (como las del upload).
 */
const SPACES = [
  {
    title: 'Espacio dentro de rejas - Comas (copia ejemplo)',
    description:
      'El espacio está dentro de la propiedad, cuenta con cámaras para seguridad.',
    type: 'secure',
    capacity: 1,
    length: 2.5,
    width: 1.2,
    height: null,
    price_per_hour: 2.0,
    price_per_day: 8.0,
    price_per_week: 30.0,
    price_per_month: 100.0,
    currency: 'PEN',
    features: [],
    images: [
      'http://10.0.2.2:3000/uploads/parking/cedd14d4-0b1f-4abb-b9e9-9246c2ade0d6.jpg',
      'http://10.0.2.2:3000/uploads/parking/015916d9-8c13-4c4b-a17a-323494cd6ee2.jpg',
      'http://10.0.2.2:3000/uploads/parking/119d6e3f-1388-4220-a4c5-ec9c361d119f.jpg',
    ],
    latitude: -11.9478327,
    longitude: -77.0643356,
    address: 'Calle Baquíjano y Carrillo',
    city: 'Lima',
    district: 'Comas',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: 'Ingresar con la cabeza descubierta',
    access_instructions: null,
  },
  {
    title: 'Cochera techada - San Miguel',
    description: 'Espacio cubierto, acceso por portón eléctrico.',
    type: 'covered',
    capacity: 2,
    length: 3.0,
    width: 1.5,
    height: 2.2,
    price_per_hour: 3.5,
    price_per_day: 12.0,
    price_per_week: 70.0,
    price_per_month: 240.0,
    currency: 'PEN',
    features: ['techado', 'portón'],
    images: [],
    latitude: -12.0777,
    longitude: -77.086,
    address: 'Av. La Marina 2000',
    city: 'Lima',
    district: 'San Miguel',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: 'Tocar timbre 2B',
  },
  {
    title: 'Parking exterior vigilado - Los Olivos',
    description: 'Zona abierta con personal de seguridad.',
    type: 'outdoor',
    capacity: 1,
    length: 2.4,
    width: 1.1,
    height: null,
    price_per_hour: 1.5,
    price_per_day: 6.0,
    price_per_week: 25.0,
    price_per_month: 90.0,
    currency: 'PEN',
    features: [],
    images: [],
    latitude: -11.955,
    longitude: -77.07,
    address: 'Mz. A Lt. 15',
    city: 'Lima',
    district: 'Los Olivos',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: null,
  },
  {
    title: 'Garaje cerrado - Miraflores',
    description: 'Garaje privado para 1 moto, llave propia.',
    type: 'garage',
    capacity: 1,
    length: 2.6,
    width: 1.25,
    height: 2.0,
    price_per_hour: 4.0,
    price_per_day: 15.0,
    price_per_week: 85.0,
    price_per_month: 280.0,
    currency: 'PEN',
    features: ['cerradura'],
    images: [],
    latitude: -12.1194,
    longitude: -77.0342,
    address: 'Calle Berlin 480',
    city: 'Lima',
    district: 'Miraflores',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: 'No dejar objetos de valor',
    access_instructions: 'Portón blanco, código en portería',
  },
  {
    title: 'Espacio en calle - Jesús María',
    description: 'Estacionamiento en vía residencial, zona tranquila.',
    type: 'street',
    capacity: 1,
    length: 2.2,
    width: 1.0,
    height: null,
    price_per_hour: 1.0,
    price_per_day: 5.0,
    price_per_week: 20.0,
    price_per_month: 75.0,
    currency: 'PEN',
    features: [],
    images: [],
    latitude: -12.07,
    longitude: -77.05,
    address: 'Jr. Gálvez 1200',
    city: 'Lima',
    district: 'Jesús María',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: null,
  },
  {
    title: 'Cochera privada - Surco',
    description: 'Acceso directo desde la vereda, ideal moto mediana.',
    type: 'private',
    capacity: 1,
    length: 2.45,
    width: 1.15,
    height: null,
    price_per_hour: 2.5,
    price_per_day: 10.0,
    price_per_week: 55.0,
    price_per_month: 190.0,
    currency: 'PEN',
    features: ['privado'],
    images: [],
    latitude: -12.085,
    longitude: -76.977,
    address: 'Av. Benavides 3200',
    city: 'Lima',
    district: 'Santiago de Surco',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: 'Timbre negro',
  },
  {
    title: 'Estacionamiento techado - La Molina',
    description: 'Bajo techo, cerca de universidad.',
    type: 'covered',
    capacity: 2,
    length: 3.2,
    width: 1.4,
    height: 2.5,
    price_per_hour: 3.0,
    price_per_day: 11.0,
    price_per_week: 65.0,
    price_per_month: 220.0,
    currency: 'PEN',
    features: ['techado', '2 motos'],
    images: [],
    latitude: -12.0736,
    longitude: -76.9568,
    address: 'Av. Flora Tristán 580',
    city: 'Lima',
    district: 'La Molina',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: null,
  },
  {
    title: 'Lote vigilado 24h - Callao',
    description: 'Área delimitada con malla, cámaras y guardia nocturno.',
    type: 'secure',
    capacity: 3,
    length: 4.0,
    width: 2.0,
    height: null,
    price_per_hour: 2.0,
    price_per_day: 9.0,
    price_per_week: 45.0,
    price_per_month: 160.0,
    currency: 'PEN',
    features: ['vigilancia', 'varias motos'],
    images: [],
    latitude: -12.0464,
    longitude: -77.1185,
    address: 'Av. Oscar R. Benavides 2500',
    city: 'Callao',
    district: 'Callao',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: 'Horario de ingreso hasta las 22:00',
    access_instructions: 'Mostrar DNI en caseta',
  },
  {
    title: 'Patio exterior - Villa El Salvador',
    description: 'Espacio descubierto en condominio cerrado.',
    type: 'outdoor',
    capacity: 1,
    length: 2.3,
    width: 1.05,
    height: null,
    price_per_hour: 0.8,
    price_per_day: 4.0,
    price_per_week: 18.0,
    price_per_month: 65.0,
    currency: 'PEN',
    features: [],
    images: [],
    latitude: -12.2167,
    longitude: -76.9433,
    address: 'Mz. F Lt. 8',
    city: 'Lima',
    district: 'Villa El Salvador',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: null,
    access_instructions: 'Ingresar por puerta principal',
  },
  {
    title: 'Box en edificio - Magdalena',
    description: 'Estacionamiento subterráneo del edificio, rampa amplia.',
    type: 'garage',
    capacity: 1,
    length: 2.55,
    width: 1.2,
    height: 2.1,
    price_per_hour: 3.2,
    price_per_day: 13.0,
    price_per_week: 72.0,
    price_per_month: 250.0,
    currency: 'PEN',
    features: ['subterráneo'],
    images: [],
    latitude: -12.0967,
    longitude: -77.0636,
    address: 'Av. Javier Prado Este 4200',
    city: 'Lima',
    district: 'Magdalena del Mar',
    country: 'Perú',
    status: 'available',
    is_available: true,
    rules: 'Casco obligatorio en rampa',
    access_instructions: 'Tarjeta magnética en conserjería',
  },
];

function countValue(row) {
  if (!row) {
    return 0;
  }
  const v = row.c ?? row.count ?? Object.values(row)[0];
  return Number(v);
}

/**
 * Columnas `features` e `images` son tipo JSON en PostgreSQL.
 * Si pasas un array JS, node-pg puede mandarlos como array PG `{a,b}` y falla el cast a json.
 * Hay que enviar siempre un string JSON (como en ParkingSpaceRepository.mapToDatabase).
 */
function jsonStringifyArray(value) {
  const arr = Array.isArray(value) ? value : [];
  return JSON.stringify(arr);
}

async function main() {
  const conn = knexConfig.development.connection;
  console.log('\n=== Conexión que usa este script (revisa que sea la MISMA que en DBeaver/pgAdmin) ===');
  console.log({
    host: conn.host,
    port: conn.port,
    database: conn.database,
    user: conn.user,
  });
  console.log('Owner ID:', OWNER_ID, '\n');

  try {
    await db.raw('select 1');
  } catch (e) {
    console.error('No se pudo conectar a PostgreSQL:', e.message);
    process.exit(1);
  }

  const exists = await db('users').where({ id: OWNER_ID }).first();
  if (!exists) {
    console.error(
      'No existe un usuario con ese id en `users`. Ajusta SEED_OWNER_ID o crea el usuario primero.',
    );
    console.error(
      'Usuarios en BD (primeros 5):',
      await db('users').select('id', 'email').limit(5),
    );
    process.exit(1);
  }

  const beforeRow = await db('parking_spaces').count('* as c').first();
  const before = countValue(beforeRow);
  console.log(`Filas en parking_spaces ANTES: ${before}\n`);

  let insertedCount = 0;
  for (let i = 0; i < SPACES.length; i++) {
    const row = SPACES[i];
    try {
      const { features, images, ...rest } = row;
      const [inserted] = await db('parking_spaces')
        .insert({
          owner_id: OWNER_ID,
          ...rest,
          features: jsonStringifyArray(features),
          images: jsonStringifyArray(images),
          created_at: db.fn.now(),
          updated_at: db.fn.now(),
        })
        .returning('id');
      const id =
        inserted && typeof inserted === 'object' ? inserted.id : inserted;
      console.log(`[${i + 1}/${SPACES.length}] OK`, id, '-', row.title);
      insertedCount += 1;
    } catch (err) {
      console.error(`\n--- ERROR en fila ${i + 1}: "${row.title}" ---`);
      console.error(err.message || err);
      if (err.detail) {
        console.error('detail:', err.detail);
      }
      console.error(
        '\nLas filas anteriores ya se guardaron. Corrige el error o vacía prueba y vuelve a ejecutar.',
      );
      await db.destroy();
      process.exit(1);
    }
  }

  const afterRow = await db('parking_spaces').count('* as c').first();
  const after = countValue(afterRow);
  console.log(
    `\nListo. Insertados ahora: ${insertedCount}. Total en parking_spaces: ${after} (antes: ${before}).`,
  );
  if (after !== before + insertedCount) {
    console.warn(
      'Advertencia: el total no coincide con antes + insertados; ¿varias BDs o otro proceso?',
    );
  }
  const sample = await db('parking_spaces')
    .select('id', 'title', 'owner_id')
    .orderBy('created_at', 'desc')
    .limit(5);
  console.log('Últimos 5 por fecha:', sample);
  await db.destroy();
}

main().catch(async (err) => {
  console.error(err);
  await db.destroy();
  process.exit(1);
});
