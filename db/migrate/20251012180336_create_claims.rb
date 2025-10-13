class CreateClaims < ActiveRecord::Migration[8.0]
  def change
    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true, index: true
      t.references :user, null: true, foreign_key: true, index: true
      t.string :session_id, index: true
      t.string :claimer_name, null: false
      t.text :note

      t.timestamps
    end

    add_index :claims, [:item_id, :created_at]
  end
end
