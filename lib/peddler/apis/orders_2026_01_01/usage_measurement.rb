# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Specifies the unit of measure and quantity for a usage reading that indicates how much an item has been used.
      UsageMeasurement = Structure.new do
        # @return [String] The specific unit of measurement used to quantify this usage reading. Known values: `MILES`,
        #   `KILOMETERS`, `PERCENT`, `COUNT`.
        attribute(:unit, String, null: false)

        # @return [Float] The numerical quantity or amount of the usage reading in the specified unit.
        attribute(:value, Float, null: false)
      end
    end
  end
end
