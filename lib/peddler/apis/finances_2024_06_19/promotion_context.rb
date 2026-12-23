# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Additional information about promotions.
      PromotionContext = Structure.new do
        # @return [Array<Promotion>] The promotions that are applied, with their details.
        attribute?(:promotions, [Promotion])
      end
    end
  end
end
