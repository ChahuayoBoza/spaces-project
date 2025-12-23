/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.alterTable('users', (table) => {
    // Drop the existing enum constraint
    table.dropColumn('role');
  }).then(() => {
    return knex.schema.alterTable('users', (table) => {
      // Add the new enum with updated roles
      table.enum('role', ['motorcyclist', 'space_owner', 'admin']).defaultTo('motorcyclist').notNullable();
    });
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.alterTable('users', (table) => {
    // Drop the new enum constraint
    table.dropColumn('role');
  }).then(() => {
    return knex.schema.alterTable('users', (table) => {
      // Restore the original enum
      table.enum('role', ['user', 'owner', 'admin']).defaultTo('user').notNullable();
    });
  });
};
