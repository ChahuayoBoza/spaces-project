/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('motorcycles', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('owner_id').notNullable().references('id').inTable('users').onDelete('CASCADE');
    table.string('brand').notNullable();
    table.string('model').notNullable();
    table.integer('year').notNullable();
    table.enum('type', ['sport', 'cruiser', 'touring', 'standard', 'dual_sport', 'scooter']).notNullable();
    table.decimal('engine_size', 5, 2).notNullable(); // in cc
    table.integer('mileage').defaultTo(0).notNullable();
    table.string('color').notNullable();
    table.decimal('price_per_day', 10, 2).notNullable();
    table.string('currency', 3).defaultTo('USD').notNullable();
    table.text('description').nullable();
    table.json('features').defaultTo('[]').notNullable();
    table.json('images').defaultTo('[]').notNullable();
    table.decimal('latitude', 10, 8).notNullable();
    table.decimal('longitude', 11, 8).notNullable();
    table.string('address').nullable();
    table.string('city').nullable();
    table.string('country').nullable();
    table.enum('status', ['available', 'rented', 'maintenance', 'unavailable']).defaultTo('available').notNullable();
    table.boolean('is_available').defaultTo(true).notNullable();
    table.timestamps(true, true);

    // Indexes
    table.index('owner_id');
    table.index('type');
    table.index('status');
    table.index('is_available');
    table.index('price_per_day');
    table.index('year');
    table.index('brand');
    table.index(['latitude', 'longitude']);
    table.index('created_at');
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTable('motorcycles');
};
