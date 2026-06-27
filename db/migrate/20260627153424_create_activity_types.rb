class CreateActivityTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :activity_types do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :color, null: false
      t.string :icon

      t.timestamps
    end

    add_index :activity_types, [ :user_id, :name ], unique: true
  end
end
