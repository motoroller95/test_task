module Api
  module V1
    class OrdersController < BaseController
      def create
        render_result CreateOrder.new(order_params).call
      end

      def confirm
        render_result ConfirmOrder.new(find_order).call
      end

      def cancel
        render_result CancelOrder.new(find_order).call
      end

      private

      def render_result(result)
        if result.success?
          render json: order_json(result.value!), status: :ok
        else
          render json: { error: result.failure }, status: :unprocessable_entity
        end
      end

      def order_json(order)
        {
          id: order.id,
          status: order.status,
          amount_cents: order.amount_cents
        }
      end

      def find_order
        Order.find(params[:id])
      end

      def order_params
        params.expect(order: [ :user_id, :amount_cents, :idempotency_key ])
      end
    end
  end
end
