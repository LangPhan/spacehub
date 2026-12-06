class CreateSpaces < ActiveRecord::Migration[7.2]
  def change
    create_table :spaces do |t|
      t.references :host, null: false, foreign_key: { to_table: :users }
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.integer :category, null: false, default: 0
      t.integer :capacity, null: false, default: 4
      t.decimal :hourly_rate, precision: 10, scale: 2, null: false
      t.string :currency, null: false, default: "SGD"
      t.string :address, null: false
      t.string :city, null: false
      t.string :country, null: false, default: "Singapore"
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.string :cover_image
      t.integer :status, null: false, default: 1
      t.integer :bookings_count, null: false, default: 0
      t.decimal :average_rating, precision: 3, scale: 2, null: false, default: 0.0

      t.timestamps null: false
    end

    add_index :spaces, :slug, unique: true
    add_index :spaces, %i[status city category]
    add_index :spaces, %i[latitude longitude]
    add_index :spaces, %i[host_id status]
  end
end
