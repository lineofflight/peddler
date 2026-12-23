# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Details of an applied promotion, such as its identifier, type, and description.
      Promotion = Structure.new do
        # @return [String] The description of the promotion.
        attribute?(:promotion_description, String, from: "promotionDescription")

        # @return [PromotionDetails] Additional details for the promotion.
        attribute?(:promotion_details, PromotionDetails, from: "promotionDetails")

        # @return [String] An identifier for the promotion.
        attribute?(:promotion_id, String, from: "promotionId")

        # @return [String] The type of promotion.
        #
        # **Example:** `Coupon`
        attribute?(:promotion_type, String, from: "promotionType")
      end
    end
  end
end
