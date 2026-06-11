class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: { on_delete: :restrict }
      t.string :status, null: false, default: "created"
      t.bigint :amount_cents, null: false
      t.string :idempotency_key, null: false

      t.timestamps
    end

    add_index :orders, :idempotency_key, unique: true
  end
end
