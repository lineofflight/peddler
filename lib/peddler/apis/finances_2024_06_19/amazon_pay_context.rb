# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # Additional information related to Amazon Pay.
      AmazonPayContext = Structure.new do
        # The sales channel for the transaction.
        attribute?(:channel, String)

        # **Deprecated.** Not returned. The order type of the transaction.
        attribute?(:order_type, String, from: "orderType")

        # The Amazon-defined identifier of the solution provider.
        attribute?(:provider_id, String, from: "providerId")

        # The seller's store name where the payment event occurred.
        attribute?(:seller_store_name, String, from: "sellerStoreName")

        # **Deprecated.** Not returned. Use `sellerStoreName`. The name of the store that is related to the transaction.
        attribute?(:store_name, String, from: "storeName")
      end
    end
  end
end
