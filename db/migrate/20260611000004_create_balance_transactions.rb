class CreateBalanceTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :balance_transactions do |t|
      t.references :account, null: false, foreign_key: { on_delete: :restrict }
      t.references :order, null: false, foreign_key: { on_delete: :restrict }
      t.bigint :amount_cents, null: false

      t.datetime :created_at, null: false
    end
  end
end
