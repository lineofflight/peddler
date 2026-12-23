# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # Details of an applied promotion, such as its identifier, type, and description.
      Promotion = Structure.new do
        # The description of the promotion.
        attribute?(:promotion_description, String, from: "promotionDescription")

        # Additional details for the promotion.
        attribute?(:promotion_details, PromotionDetails, from: "promotionDetails")

        # An identifier for the promotion.
        attribute?(:promotion_id, String, from: "promotionId")

        # The type of promotion.
        #
        # **Example:** `Coupon`
        attribute?(:promotion_type, String, from: "promotionType")
      end
    end
  end
end
