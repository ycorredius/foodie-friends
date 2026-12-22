# Planned meals and template meals count whole batches of their recipe instead
# of servings. Existing meals round up, so nobody is planned less food.
class PlanMealsInWholeBatches < ActiveRecord::Migration[8.1]
  TABLES = %w[planned_meals plan_template_meals].freeze

  def up
    TABLES.each do |table|
      add_column table, :batches, :integer
      execute <<~SQL
        UPDATE #{table} SET batches = CEIL(#{table}.servings::numeric / recipes.servings)
        FROM recipes WHERE recipes.id = #{table}.recipe_id
      SQL
      change_column_null table, :batches, false
      remove_column table, :servings
    end
  end

  def down
    TABLES.each do |table|
      add_column table, :servings, :integer
      execute <<~SQL
        UPDATE #{table} SET servings = LEAST(#{table}.batches * recipes.servings, 100)
        FROM recipes WHERE recipes.id = #{table}.recipe_id
      SQL
      change_column_null table, :servings, false
      remove_column table, :batches
    end
  end
end
