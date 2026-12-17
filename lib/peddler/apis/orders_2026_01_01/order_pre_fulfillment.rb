# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Pre-fulfillment details for the order. Contains the order's current pre-fulfillment status.
      OrderPreFulfillment = Structure.new do
        # @return [String] The current pre-fulfillment status of the order. Known values: `PENDING`,
        #   `AWAITING_SELLER_ACTION`, `ACKNOWLEDGED`, `MODIFICATION_LOCKED`, `REJECTED`.
        attribute(:pre_fulfillment_status, String, null: false, from: "preFulfillmentStatus")
      end
    end
  end
end
