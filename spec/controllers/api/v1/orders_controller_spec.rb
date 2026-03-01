# spec/controllers/api/v1/orders_controller_spec.rb
require 'rails_helper'

RSpec.describe Api::V1::OrdersController, type: :controller do
  describe "POST #create" do
    let(:params) do
      {
        items: [
          { item_id: 1, qty: 2 },
          { item_id: 2, qty: 1 },
          { item_id: 3, qty: 1 }
        ]
      }
    end

    context "when order is successfully created" do
      it "returns order data in response with http status created" do
        post :create, params: params

        body = JSON.parse(response.body)

        expect(response).to have_http_status(:created)
        expect(body["data"]["order"]).to eq(
          {
            "subtotal_cents" => 2696,
            "discount_cents" => 270,
            "total_cents" => 2426,
            "estimated_prep_seconds" => 180,
            "prep_schedule" => [[1, 180], [2, 135]]
          }
        )
        expect(body["message"]).to eq(I18n.t("orders.created"))
      end
    end

    context "when order is invalid" do
      it "returns error message with nil data and http status bad_request" do
        params[:items].first[:qty] = -5

        post :create, params: params

        body = JSON.parse(response.body)

        expect(response).to have_http_status(:bad_request)
        expect(body["data"]).to be_nil
        expect(body["message"]).to eq(I18n.t("orders.errors.invalid"))
      end
    end
  end
end
