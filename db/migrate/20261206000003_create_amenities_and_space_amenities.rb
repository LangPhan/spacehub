class CreateAmenitiesAndSpaceAmenities < ActiveRecord::Migration[7.2]
  def change
    create_table :amenities do |t|
      t.string :name, null: false
      t.string :icon, null: false, default: "bi-check-circle"

      t.timestamps null: false
    end

    add_index :amenities, :name, unique: true

    create_table :space_amenities do |t|
      t.references :space, null: false, foreign_key: true
      t.references :amenity, null: false, foreign_key: true

      t.timestamps null: false
    end

    add_index :space_amenities, %i[space_id amenity_id], unique: true
  end
end
