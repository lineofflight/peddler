# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # The request body of the `cancelOrder` operation, which includes the reason for the cancellation.
      CancelOrderRequest = Structure.new do
        # @return [String] The reason code that specifies why the order is being canceled. Known values: `NO_INVENTORY`,
        #   `BUYER_CANCELLED`, `SHIPPING_ADDRESS_UNDELIVERABLE`, `CUSTOMER_EXCHANGE`, `PRICING_ERROR`.
        attribute(:cancel_reason_code, String, null: false, from: "cancelReasonCode")
      end
    end
  end
end
