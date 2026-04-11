/**
 * Sustento de titularidad para anfitriones: DNI y recibos de servicios.
 * @param { import("knex").Knex } knex
 */
exports.up = async function up(knex) {
  await knex.schema.createTable('owner_property_verifications', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table
      .uuid('user_id')
      .notNullable()
      .unique()
      .references('id')
      .inTable('users')
      .onDelete('CASCADE');
    table.string('dni_number', 32).notNullable();
    table.text('dni_front_image_url').notNullable();
    table.text('dni_back_image_url').notNullable();
    table.jsonb('utility_bill_image_urls').notNullable().defaultTo(knex.raw("'[]'::jsonb"));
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
  await knex.schema.dropTableIfExists('owner_property_verifications');
};
