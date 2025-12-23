/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.up = function(knex) {
  return knex.schema.alterTable('parking_spaces', (table) => {
    // Remove motorcycle-specific columns
    table.dropColumn('brand');
    table.dropColumn('model');
    table.dropColumn('year');
    table.dropColumn('engine_size');
    table.dropColumn('mileage');
    table.dropColumn('color');
    
    // Add parking space specific columns
    table.string('title').notNullable();
    table.integer('capacity').notNullable(); // Number of motorcycles it can hold
    table.decimal('length', 8, 2).notNullable(); // in meters
    table.decimal('width', 8, 2).notNullable(); // in meters
    table.decimal('height', 8, 2).nullable(); // in meters (optional)
    table.decimal('price_per_hour', 10, 2).notNullable();
    table.decimal('price_per_week', 10, 2).notNullable();
    table.decimal('price_per_month', 10, 2).notNullable();
    table.text('rules').nullable();
    table.text('access_instructions').nullable();
  }).then(() => {
    return knex.schema.alterTable('parking_spaces', (table) => {
      // Update type enum to parking space types
      table.dropColumn('type');
    });
  }).then(() => {
    return knex.schema.alterTable('parking_spaces', (table) => {
      table.enum('type', ['garage', 'covered', 'outdoor', 'secure', 'street', 'private']).notNullable();
    });
  });
};

/**
 * @param { import("knex").Knex } knex
 * @returns { Promise<void> }
 */
exports.down = function(knex) {
  return knex.schema.alterTable('parking_spaces', (table) => {
    // Remove parking space columns
    table.dropColumn('title');
    table.dropColumn('capacity');
    table.dropColumn('length');
    table.dropColumn('width');
    table.dropColumn('height');
    table.dropColumn('price_per_hour');
    table.dropColumn('price_per_week');
    table.dropColumn('price_per_month');
    table.dropColumn('rules');
    table.dropColumn('access_instructions');
    
    // Restore motorcycle columns
    table.string('brand').notNullable();
    table.string('model').notNullable();
    table.integer('year').notNullable();
    table.enum('type', ['sport', 'cruiser', 'touring', 'standard', 'dual_sport', 'scooter']).notNullable();
    table.decimal('engine_size', 5, 2).notNullable();
    table.integer('mileage').defaultTo(0).notNullable();
    table.string('color').notNullable();
  });
};
