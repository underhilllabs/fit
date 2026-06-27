class CreateActivities < ActiveRecord::Migration[8.0]
  def change
    create_table :activities do |t|
      t.references :user, null: false, foreign_key: true
      t.references :activity_type, null: false, foreign_key: true
      t.date :performed_on, null: false
      t.integer :duration_minutes
      t.decimal :distance, precision: 8, scale: 2
      t.string :distance_unit, null: false, default: "km"
      t.text :notes

      t.timestamps
    end

    add_index :activities, [ :user_id, :performed_on ]
  end
end
