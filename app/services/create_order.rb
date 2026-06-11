class CreateOrder
  include Dry::Monads[:result]

  def initialize(attributes)
    @attributes = attributes
  end

  def call
    # тут можно и валидацию добавить и что угодно еще.
    ActiveRecord::Base.transaction do
      order = Order.create!(@attributes)
      # и тут как-то дополнительно процессить ордер ТОЛЬКО если он новый

      Success(order)
    end
  rescue ActiveRecord::RecordNotUnique
    Success(Order.find_by!(idempotency_key: @attributes[:idempotency_key]))
  end
end
