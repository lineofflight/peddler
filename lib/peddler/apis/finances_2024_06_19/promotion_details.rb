# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # Additional details for the promotion.
      PromotionDetails = Structure.new do
        # The identifier of the payment event that the promotion is associated with.
        attribute?(:payment_event_id, String, from: "paymentEventId")

        # The number of times the promotion was redeemed.
        attribute?(:redemption_count, Integer, from: "redemptionCount")
      end
    end
  end
end
