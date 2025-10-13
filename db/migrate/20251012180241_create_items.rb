class CreateItems < ActiveRecord::Migration[8.0]
  def change
    create_table :items do |t|
      t.references :wishlist, null: false, foreign_key: true, index: true
      t.string :name, null: false
      t.text :description
      t.string :url
      t.decimal :price, precision: 10, scale: 2
      t.integer :quantity, default: 1, null: false
      t.integer :priority
      t.integer :position
      t.integer :claims_count, default: 0, null: false

      t.timestamps
    end

    add_index :items, [:wishlist_id, :position]
  end
end
