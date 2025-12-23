/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.createTable('users', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.string('email').unique().notNullable();
    table.string('password_hash').notNullable();
    table.string('first_name').notNullable();
    table.string('last_name').notNullable();
    table.string('phone').nullable();
    table.enum('role', ['user', 'owner', 'admin']).defaultTo('user').notNullable();
    table.boolean('is_email_verified').defaultTo(false).notNullable();
    table.boolean('is_active').defaultTo(true).notNullable();
    table.string('profile_image').nullable();
    table.timestamps(true, true);

    // Indexes
    table.index('email');
    table.index('role');
    table.index('is_active');
    table.index('created_at');
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.dropTable('users');
};
