# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # The financial appraisal details for a trade-in product.
      TradeInValuation = Structure.new do
        # @return [String] The name of the lienholder. Present only when a loan payoff amount exists.
        attribute?(:lienholder_name, String, from: "lienholderName")

        # @return [Money] The outstanding loan or finance balance on the trade-in product. Absent when the product is
        #   owned outright.
        attribute?(:loan_payoff_amount, Money, from: "loanPayoffAmount")

        # @return [Money] The estimated trade-in value of the product.
        attribute?(:valuation_amount, Money, from: "valuationAmount")

        # @return [String] The URL to the complete valuation report.
        attribute?(:valuation_url, String, from: "valuationUrl")
      end
    end
  end
end
