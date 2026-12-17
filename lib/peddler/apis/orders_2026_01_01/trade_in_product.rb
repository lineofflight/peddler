# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Contains details about the trade-in product.
      TradeInProduct = Structure.new do
        # @return [String] The brand or manufacturer of the trade-in product.
        attribute?(:brand, String)

        # @return [Array<ItemIdentifier>] Additional identifiers associated with the trade-in product.
        attribute?(:item_identifiers, [ItemIdentifier], from: "itemIdentifiers")

        # @return [String] The model name of the trade-in product.
        attribute?(:model_name, String, from: "modelName")

        # @return [String] The variant designation of the trade-in product.
        attribute?(:model_variant, String, from: "modelVariant")

        # @return [String] The model year of the trade-in product.
        attribute?(:model_year, String, from: "modelYear")
      end
    end
  end
end
