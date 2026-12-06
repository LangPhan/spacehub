class CreateBookings < ActiveRecord::Migration[7.2]
  def change
    create_table :bookings do |t|
      t.references :space, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: { to_table: :users }
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.integer :guests_count, null: false, default: 1
      t.decimal :subtotal, precision: 10, scale: 2, null: false
      t.decimal :service_fee, precision: 10, scale: 2, null: false
      t.decimal :tax_amount, precision: 10, scale: 2, null: false, default: 0.0
      t.decimal :total_amount, precision: 10, scale: 2, null: false
      t.integer :status, null: false, default: 0
      t.integer :payment_status, null: false, default: 0
      t.string :stripe_session_id
      t.string :stripe_payment_intent_id
      t.datetime :confirmed_at
      t.text :notes

      t.timestamps null: false
    end

    add_index :bookings, :stripe_session_id, unique: true
    add_index :bookings, %i[space_id status start_time end_time]
    add_index :bookings, %i[customer_id status]
  end
end
