class CancelOrder
  include Dry::Monads[:result]

  def initialize(order)
    @order = order
  end

  def call
    @order.with_lock do
      if @order.canceled?
        Success(@order)
      elsif !@order.may_cancel?
        Failure(:invalid_state)
      else
        rollback_money!
        @order.cancel!
        Success(@order)
      end
    end
  end

  private

  def rollback_money!
    net_cents = @order.balance_transactions.sum(:amount_cents)
    return if net_cents.zero?

    # тут еще можно подумать о том что каким-то образом net_cents будет > 0 и нужно отнимать, но не беру это во внимание
    AccountBalance.new(@order.account, @order).add!(Money.new(-net_cents))
  end
end
