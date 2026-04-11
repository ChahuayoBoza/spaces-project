/**
 * Verificación del motociclista: tarjeta de propiedad del vehículo y datos de la moto.
 * @param { import("knex").Knex } knex
 */
exports.up = async function up(knex) {
  await knex.schema.createTable('rider_vehicle_verifications', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table
      .uuid('user_id')
      .notNullable()
      .unique()
      .references('id')
      .inTable('users')
      .onDelete('CASCADE');
    table.text('ownership_card_image_url').notNullable();
    table.string('motorcycle_brand', 80).notNullable();
    table.string('motorcycle_model', 80).notNullable();
    table.integer('motorcycle_year').notNullable();
    table.string('license_plate', 24).notNullable();
    table.string('motorcycle_color', 40).notNullable();
    table.string('status', 20).notNullable().defaultTo('pending');
    table.text('admin_notes').nullable();
    table.timestamps(true, true);
    table.index('user_id');
    table.index('status');
  });
};

/**
 * @param { import("knex").Knex } knex
 */
exports.down = async function down(knex) {
  await knex.schema.dropTableIfExists('rider_vehicle_verifications');
};
