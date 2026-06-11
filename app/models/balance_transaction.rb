# == Schema Information
#
# Table name: balance_transactions
#
#  id           :bigint           not null, primary key
#  amount_cents :bigint           not null
#  created_at   :datetime         not null
#  account_id   :bigint           not null
#  order_id     :bigint           not null
#
# Indexes
#
#  index_balance_transactions_on_account_id  (account_id)
#  index_balance_transactions_on_order_id    (order_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id) ON DELETE => restrict
#  fk_rails_...  (order_id => orders.id) ON DELETE => restrict
#
class BalanceTransaction < ApplicationRecord
  belongs_to :account
  belongs_to :order

  monetize :amount_cents

  def readonly?
    persisted?
  end

  before_destroy { raise ActiveRecord::ReadOnlyRecord, "balance transactions are immutable" }
end
