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
FactoryBot.define do
  factory :order do
    user
    amount_cents { 1_000 }
    sequence(:idempotency_key) { |n| "order-key-#{n}" }
  end
end
