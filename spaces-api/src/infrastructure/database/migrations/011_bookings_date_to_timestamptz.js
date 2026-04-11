/**
 * Las columnas eran tipo DATE: reservas por horas el mismo día se guardaban sin hora
 * y al leerlas start_date === end_date → Error "End date must be after start date".
 *
 * @param { import("knex").Knex } knex
 */
exports.up = async function (knex) {
  await knex.raw(`
    ALTER TABLE bookings
      ALTER COLUMN start_date TYPE TIMESTAMPTZ USING (start_date::timestamp AT TIME ZONE 'UTC'),
      ALTER COLUMN end_date TYPE TIMESTAMPTZ USING (end_date::timestamp AT TIME ZONE 'UTC');
  `);
};

/**
 * @param { import("knex").Knex } knex
 */
exports.down = async function (knex) {
  await knex.raw(`
    ALTER TABLE bookings
      ALTER COLUMN start_date TYPE DATE USING ((start_date AT TIME ZONE 'UTC')::date),
      ALTER COLUMN end_date TYPE DATE USING ((end_date AT TIME ZONE 'UTC')::date);
  `);
};
