# lib/latest_stock_price/client.rb
require "net/http"
require "json"

module LatestStockPrice
  class Client
    BASE_URL = "https://latest-stock-price.p.rapidapi.com"

    def initialize
      @headers = {
        "X-RapidAPI-Host" => "latest-stock-price.p.rapidapi.com",
        "X-RapidAPI-Key" => "a2be8b96e6mshb1b42e9f68399adp10f969jsnc12ed2071c0a"
      }
    end

    def price_all
      request("/any")
    end

    def equities
      request("/equities")
    end

    private

    def request(endpoint)
      uri = URI("#{BASE_URL}#{endpoint}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      request = Net::HTTP::Get.new(uri, @headers)
      response = http.request(request)

      raise "Error: #{response.message}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    end
  end
end
