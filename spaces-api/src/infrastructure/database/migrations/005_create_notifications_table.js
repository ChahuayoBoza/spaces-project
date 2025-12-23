/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('notifications', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id').notNullable().references('id').inTable('users').onDelete('CASCADE');
    table.string('type').notNullable(); // booking_created, booking_confirmed, etc.
    table.string('title').notNullable();
    table.text('message').notNullable();
    table.json('data').nullable(); // Additional data for the notification
    table.boolean('is_read').defaultTo(false).notNullable();
    table.timestamp('read_at').nullable();
    table.timestamps(true, true);

    // Indexes
    table.index('user_id');
    table.index('type');
    table.index('is_read');
    table.index('created_at');
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTable('notifications');
};
