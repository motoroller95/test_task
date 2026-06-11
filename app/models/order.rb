# == Schema Information
#
# Table name: orders
#
#  id              :bigint           not null, primary key
#  amount_cents    :bigint           not null
#  idempotency_key :string           not null
#  status          :string           default("created"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  user_id         :bigint           not null
#
# Indexes
#
#  index_orders_on_idempotency_key  (idempotency_key) UNIQUE
#  index_orders_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id) ON DELETE => restrict
#
class Order < ApplicationRecord
  include AASM

  belongs_to :user
  has_many :balance_transactions, dependent: :restrict_with_exception

  monetize :amount_cents

  aasm column: :status do
    state :created, initial: true
    state :successful
    state :canceled

    event :confirm do
      transitions from: :created, to: :successful
    end

    event :cancel do
      transitions from: %i[created successful], to: :canceled
    end
  end

  def account
    user.account
  end
end
