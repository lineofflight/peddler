# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Information about the physical condition and quality of a trade-in product.
      TradeInCondition = Structure.new do
        # @return [Array<UsageReading>] Usage measurements for the trade-in product at the time of valuation.
        attribute?(:usage_readings, [UsageReading], from: "usageReadings")
      end
    end
  end
end
