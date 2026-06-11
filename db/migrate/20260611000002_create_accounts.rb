class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.references :user, null: false, foreign_key: { on_delete: :restrict }
      t.bigint :balance_cents, null: false, default: 0

      t.timestamps
    end

    add_check_constraint :accounts, "balance_cents >= 0", name: "accounts_balance_non_negative"
  end
end
