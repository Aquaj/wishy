class CreateWishlists < ActiveRecord::Migration[8.0]
  def change
    create_table :wishlists do |t|
      t.references :user, foreign_key: true, null: true, index: true
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description
      t.string :password_digest
      t.string :ownership_token_digest, null: false
      t.integer :items_count, default: 0, null: false

      t.timestamps
    end

    add_index :wishlists, :slug, unique: true
    add_index :wishlists, :ownership_token_digest
  end
end
