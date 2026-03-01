class Api::V1::OrdersController < Api::V1::BaseController

  def create
    order = PlaceOrder.new(order_params[:items]).call
    if order.present?
      render json: { data: { order: order }, message: I18n.t('orders.created') }, status: :created
    else
      render json: { data: nil, message: I18n.t('orders.errors.invalid') }, status: :bad_request
    end
  end

  private

  def order_params
    params.permit(items: [:item_id, :qty])
  end
end
