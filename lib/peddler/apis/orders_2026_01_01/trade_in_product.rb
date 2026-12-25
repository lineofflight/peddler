# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Orders20260101
      # Contains details about the trade-in product.
      TradeInProduct = Structure.new do
        # The brand or manufacturer of the trade-in product.
        attribute?(:brand, String)

        # Additional identifiers associated with the trade-in product.
        attribute?(:item_identifiers, [ItemIdentifier], from: "itemIdentifiers")

        # The model name of the trade-in product.
        attribute?(:model_name, String, from: "modelName")

        # The variant designation of the trade-in product.
        attribute?(:model_variant, String, from: "modelVariant")

        # The model year of the trade-in product.
        attribute?(:model_year, String, from: "modelYear")
      end
    end
  end
end
