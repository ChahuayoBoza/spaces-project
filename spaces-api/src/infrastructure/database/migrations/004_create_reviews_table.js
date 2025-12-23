/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('reviews', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id').notNullable().references('id').inTable('users').onDelete('CASCADE');
    table.uuid('motorcycle_id').notNullable().references('id').inTable('motorcycles').onDelete('CASCADE');
    table.uuid('booking_id').notNullable().references('id').inTable('bookings').onDelete('CASCADE');
    table.integer('rating').notNullable(); // 1-5 stars
    table.text('comment').nullable();
    table.boolean('is_verified').defaultTo(false).notNullable();
    table.timestamps(true, true);

    // Indexes
    table.index('user_id');
    table.index('motorcycle_id');
    table.index('booking_id');
    table.index('rating');
    table.index('created_at');
    
    // Unique constraint to prevent multiple reviews for the same booking
    table.unique('booking_id');
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTable('reviews');
};
