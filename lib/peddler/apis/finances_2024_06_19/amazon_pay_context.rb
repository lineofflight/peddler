# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Additional information related to Amazon Pay.
      AmazonPayContext = Structure.new do
        # @return [String] The sales channel for the transaction.
        attribute?(:channel, String)

        # @return [String] **Deprecated.** Not returned. The order type of the transaction.
        attribute?(:order_type, String, from: "orderType")

        # @return [String] The Amazon-defined identifier of the solution provider.
        attribute?(:provider_id, String, from: "providerId")

        # @return [String] The seller's store name where the payment event occurred.
        attribute?(:seller_store_name, String, from: "sellerStoreName")

        # @return [String] **Deprecated.** Not returned. Use `sellerStoreName`. The name of the store that is related to
        #   the transaction.
        attribute?(:store_name, String, from: "storeName")
      end
    end
  end
end
