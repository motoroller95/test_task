require "rails_helper"

RSpec.describe AccountBalance, type: :service do
  let(:user) { create(:user) }
  let(:account) { create(:account, user:, balance_cents: 0) }
  let(:order) { create(:order, user:) }

  describe "#add!" do
    it "appends a positive ledger entry and raises the balance" do
      described_class.new(account, order).add!(Money.new(1_000))

      expect(account.reload.balance_cents).to eq(1_000)
      expect(account.balance_transactions.last.amount_cents).to eq(1_000)
    end
  end

  describe "#subtract!" do
    it "appends a negative ledger entry and lowers the balance" do
      account.update!(balance_cents: 1_000)

      described_class.new(account, order).subtract!(Money.new(400))

      expect(account.reload.balance_cents).to eq(600)
      expect(account.balance_transactions.last.amount_cents).to eq(-400)
    end

    it "raises CantSubtract when the balance would go negative" do
      expect { described_class.new(account, order).subtract!(Money.new(1)) }
        .to raise_error(AccountBalance::CantSubtract)
      expect(account.reload.balance_cents).to eq(0)
      expect(account.balance_transactions).to be_empty
    end
  end

  describe "#change" do
    it "runs add and subtract together under one account lock" do
      described_class.new(account, order).change do |balance|
        balance.add(Money.new(1_000))
        balance.subtract(Money.new(250))
      end

      expect(account.reload.balance_cents).to eq(750)
      expect(account.balance_transactions.count).to eq(2)
    end
  end
end
