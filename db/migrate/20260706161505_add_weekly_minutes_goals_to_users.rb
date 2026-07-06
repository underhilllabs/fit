class AddWeeklyMinutesGoalsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :weekly_minutes_goal, :integer, null: false, default: 150
    add_column :users, :weekly_minutes_minimum, :integer, null: false, default: 90
  end
end
