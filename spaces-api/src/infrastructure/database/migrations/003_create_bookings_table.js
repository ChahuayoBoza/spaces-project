/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('bookings', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id').notNullable().references('id').inTable('users').onDelete('CASCADE');
    table.uuid('motorcycle_id').notNullable().references('id').inTable('motorcycles').onDelete('CASCADE');
    table.date('start_date').notNullable();
    table.date('end_date').notNullable();
    table.integer('total_days').notNullable();
    table.decimal('price_per_day', 10, 2).notNullable();
    table.string('currency', 3).defaultTo('USD').notNullable();
    table.decimal('total_price', 10, 2).notNullable();
    table.enum('status', ['pending', 'confirmed', 'active', 'completed', 'cancelled']).defaultTo('pending').notNullable();
    table.text('notes').nullable();
    table.string('pickup_location').nullable();
    table.string('return_location').nullable();
    table.timestamps(true, true);

    // Indexes
    table.index('user_id');
    table.index('motorcycle_id');
    table.index('status');
    table.index('start_date');
    table.index('end_date');
    table.index('created_at');
    
    // Composite indexes for common queries
    table.index(['motorcycle_id', 'start_date', 'end_date']);
    table.index(['user_id', 'status']);
    table.index(['status', 'start_date']);
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTable('bookings');
};
