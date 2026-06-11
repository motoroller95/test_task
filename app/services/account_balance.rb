class AccountBalance
  class CantSubtract < StandardError; end

  attr_accessor :account, :reference

  def initialize(account, reference = nil)
    @account = account
    @reference = reference
  end

  def change
    with_account_lock { yield self }
  end

  def add!(...)
    change { add(...) }
  end

  def add(amount)
    transfer(amount.cents)
  end

  def subtract!(...)
    change { subtract(...) }
  end

  def subtract(amount)
    raise CantSubtract unless can_subtract?(amount.cents)

    transfer(-amount.cents)
  end

  def can_subtract?(amount_cents)
    amount_cents.between?(0, account.balance_cents)
  end

  private

  def transfer(signed_cents)
    return if signed_cents.zero?

    account.balance_transactions.create!(order: reference, amount_cents: signed_cents)
    account.update!(balance_cents: account.balance_cents + signed_cents)
  end

  def with_account_lock
    previous = @locked
    @locked = true
    account.with_lock(!previous) { yield }.tap { @locked = previous }
  end
end
