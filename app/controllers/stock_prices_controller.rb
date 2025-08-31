# app/controllers/stock_prices_controller.rb
class StockPricesController < ApplicationController
    before_action :set_client

    # GET /stock_prices/price_all
    def price_all
      prices = @client.price_all
      renderResponse(200, "Success fetch strocks", true, :ok, prices)
    rescue StandardError => e
      renderResponse(500, e.message, false, :internal_server_error, nil)
    end

    # GET /stock_prices/equities
    def equities
      equities = @client.equities
      renderResponse(200, e.message, true, :ok, equities)
    rescue StandardError => e
      renderResponse(500, e.message, false, :internal_server_error, nil)
    end

    private

    def set_client
      @client = LatestStockPrice::Client.new
    end
end
