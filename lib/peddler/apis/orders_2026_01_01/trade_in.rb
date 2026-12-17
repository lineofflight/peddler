# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Information about a single trade-in item submitted by the customer toward the purchase of an order item.
      # Trade-ins are only present for orders in the Amazon Autos program.
      TradeIn = Structure.new do
        # @return [TradeInCondition] Information about the physical condition and quality of the trade-in product.
        attribute?(:condition, TradeInCondition)

        # @return [TradeInProduct] Information about the product being submitted for trade-in.
        attribute?(:product, TradeInProduct)

        # @return [TradeInValuation] The financial appraisal details for the trade-in product.
        attribute?(:valuation, TradeInValuation)
      end
    end
  end
end
