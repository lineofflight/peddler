# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Additional product identifier. Each identifier consists of a `type` and a `value`.
      ItemIdentifier = Structure.new do
        # @return [String] The type of identifier.
        #
        # **Possible values**: `VIN` (vehicle identification number), `VRN` (vehicle registration number),
        #   `STOCK_NUMBER` (the seller's stock number)
        attribute(:type, String, null: false)

        # @return [String] The identifier's value. For example, the vehicle's VIN when `type` is `VIN`.
        attribute(:value, String, null: false)
      end
    end
  end
end
