# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Additional information about the order.
      OrderContext = Structure.new do
        # @return [String] The order identifier that the seller assigned to the order.
        attribute?(:seller_order_id, String, from: "sellerOrderId")
      end
    end
  end
end
