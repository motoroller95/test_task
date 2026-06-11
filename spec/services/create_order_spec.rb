require "rails_helper"

RSpec.describe CreateOrder, type: :service do
  let(:user) { create(:user) }

  def attributes(key: "create-1")
    { user_id: user.id, amount_cents: 1_000, idempotency_key: key }
  end

  it "creates a new order" do
    result = described_class.new(attributes).call

    expect(result).to be_success
    expect(result.value!).to be_persisted
    expect(result.value!).to be_created
  end

  it "is idempotent: a repeated idempotency_key returns the existing order" do
    first = described_class.new(attributes(key: "same")).call.value!
    second = described_class.new(attributes(key: "same")).call.value!

    expect(second.id).to eq(first.id)
    expect(Order.where(idempotency_key: "same").count).to eq(1)
  end
end
