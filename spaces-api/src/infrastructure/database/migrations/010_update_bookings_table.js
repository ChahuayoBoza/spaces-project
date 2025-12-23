/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.alterTable('bookings', (table) => {
    // Drop the old motorcycle_id column and its references
    table.dropForeign('motorcycle_id');
    table.dropColumn('motorcycle_id');
    
    // Add the new parking_space_id column
    table.uuid('parking_space_id').notNullable().references('id').inTable('parking_spaces').onDelete('CASCADE');
    
    // Add new columns for parking space bookings
    table.json('motorcycle_info').nullable(); // Store motorcycle info as JSON
    table.text('access_instructions').nullable();
    
    // Add new indexes
    table.index('parking_space_id');
    table.index(['parking_space_id', 'start_date', 'end_date']);
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.alterTable('bookings', (table) => {
    // Revert changes
    table.dropForeign('parking_space_id');
    table.dropColumn('parking_space_id');
    table.dropColumn('motorcycle_info');
    table.dropColumn('access_instructions');
    
    // Add back motorcycle_id
    table.uuid('motorcycle_id').notNullable().references('id').inTable('motorcycles').onDelete('CASCADE');
    
    // Restore indexes
    table.dropIndex(['parking_space_id', 'start_date', 'end_date']);
    table.index(['motorcycle_id', 'start_date', 'end_date']);
  });
};
