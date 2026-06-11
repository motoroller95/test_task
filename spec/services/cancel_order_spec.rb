require "rails_helper"

RSpec.describe CancelOrder, type: :service do
  let(:user) { create(:user) }
  let!(:account) { create(:account, user:, balance_cents: 1_000) }
  let(:order) { create(:order, user:, amount_cents: 1_000) }

  context "when the order was successful" do
    before { ConfirmOrder.new(order).call }

    it "reverses the ledger with a compensating entry and refunds the balance" do
      result = described_class.new(order.reload).call

      expect(result).to be_success
      expect(order.reload).to be_canceled
      expect(account.reload.balance_cents).to eq(1_000)
    end

    it "leaves the original entries untouched (append-only)" do
      original = order.balance_transactions.to_a

      described_class.new(order.reload).call

      expect(order.balance_transactions.count).to eq(2)
      expect(BalanceTransaction.where(id: original.map(&:id)).pluck(:amount_cents)).to eq([ -1_000 ])
      expect(order.balance_transactions.sum(:amount_cents)).to eq(0)
    end

    it "is idempotent: a second cancel posts nothing more" do
      described_class.new(order.reload).call
      result = described_class.new(order.reload).call

      expect(result).to be_success
      expect(order.balance_transactions.count).to eq(2)
      expect(account.reload.balance_cents).to eq(1_000)
    end
  end

  context "when the order was only created (never posted)" do
    it "cancels without writing any ledger entry" do
      result = described_class.new(order).call

      expect(result).to be_success
      expect(order.reload).to be_canceled
      expect(order.balance_transactions).to be_empty
      expect(account.reload.balance_cents).to eq(1_000)
    end
  end
end
