require "rails_helper"

RSpec.describe ConfirmOrder, type: :service do
  let(:user) { create(:user) }
  let!(:account) { create(:account, user:, balance_cents: 1_000) }
  let(:order) { create(:order, user:, amount_cents: 1_000) }

  it "confirms the order, posts one entry and debits the account" do
    result = described_class.new(order).call

    expect(result).to be_success
    expect(order.reload).to be_successful
    expect(order.balance_transactions.count).to eq(1)
    expect(account.reload.balance_cents).to eq(0)
  end

  it "is idempotent: a second call posts nothing more" do
    described_class.new(order).call
    result = described_class.new(order.reload).call

    expect(result).to be_success
    expect(order.balance_transactions.count).to eq(1)
    expect(account.reload.balance_cents).to eq(0)
  end

  it "fails with :insufficient_funds when the balance is too low" do
    account.update!(balance_cents: 999)

    result = described_class.new(order).call

    expect(result).to be_failure
    expect(result.failure).to eq(:insufficient_funds)
    expect(order.reload).to be_created
    expect(order.balance_transactions).to be_empty
    expect(account.reload.balance_cents).to eq(999)
  end

  it "fails with :invalid_state when the order cannot be confirmed" do
    order.cancel!

    result = described_class.new(order).call

    expect(result).to be_failure
    expect(result.failure).to eq(:invalid_state)
    expect(account.reload.balance_cents).to eq(1_000)
  end
end
