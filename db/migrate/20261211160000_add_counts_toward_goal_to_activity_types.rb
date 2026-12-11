class AddCountsTowardGoalToActivityTypes < ActiveRecord::Migration[8.0]
  def change
    add_column :activity_types, :counts_toward_goal, :boolean, null: false, default: true
  end
end
