require "rails_helper"

RSpec.describe "Api::V1::Orders", type: :request do
  let(:user) { create(:user) }
  let!(:account) { create(:account, user:, balance_cents: 1_000) }

  def create_order(key: "req-1", amount: 1_000)
    post "/api/v1/orders",
         params: { order: { user_id: user.id, amount_cents: amount, idempotency_key: key } },
         as: :json
  end

  describe "the create -> confirm -> cancel lifecycle" do
    it "moves money on confirm and restores it on cancel" do
      create_order
      expect(response).to have_http_status(:ok)
      order_id = response.parsed_body["id"]

      post "/api/v1/orders/#{order_id}/confirm", as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["status"]).to eq("successful")
      expect(user.account.reload.balance_cents).to eq(0)

      post "/api/v1/orders/#{order_id}/cancel", as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["status"]).to eq("canceled")
      expect(user.account.reload.balance_cents).to eq(1_000)
    end
  end

  describe "idempotent creation" do
    it "returns the same order for a repeated idempotency_key" do
      create_order(key: "same-key")
      first_id = response.parsed_body["id"]
      expect(response).to have_http_status(:ok)

      create_order(key: "same-key")
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["id"]).to eq(first_id)
      expect(Order.where(idempotency_key: "same-key").count).to eq(1)
    end
  end

  describe "illegal transition" do
    it "returns 422 when confirming a canceled order" do
      create_order
      order_id = response.parsed_body["id"]
      post "/api/v1/orders/#{order_id}/cancel", as: :json

      post "/api/v1/orders/#{order_id}/confirm", as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body["error"]).to eq("invalid_state")
    end
  end

  describe "missing order" do
    it "returns 404" do
      post "/api/v1/orders/0/confirm", as: :json
      expect(response).to have_http_status(:not_found)
    end
  end
end
