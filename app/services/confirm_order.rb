class ConfirmOrder
  include Dry::Monads[:result]

  def initialize(order)
    @order = order
  end

  def call
    @order.with_lock do
      if @order.successful?
        Success(@order)
      elsif !@order.may_confirm?
        Failure(:invalid_state)
      else
        AccountBalance.new(@order.account, @order).subtract!(@order.amount)
        @order.confirm!
        Success(@order)
      end
    end
  rescue AccountBalance::CantSubtract
    Failure(:insufficient_funds)
  end
end
