# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # A single usage measurement for the trade-in product.
      UsageReading = Structure.new do
        # @return [UsageMeasurement] The recorded value and its unit of measure.
        attribute(:measurement, UsageMeasurement, null: false)

        # @return [String] The type of usage measurement.
        #
        # **Possible values**: `ODOMETER`, `BATTERY_HEALTH`, `CHARGE_CYCLES`
        attribute(:type, String, null: false)
      end
    end
  end
end
