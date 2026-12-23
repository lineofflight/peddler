# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # A payment instrument that was charged for a transaction.
      Payment = Structure.new do
        # @return [String] The last four digits of the payment instrument.
        attribute?(:account_tail, String, from: "accountTail")

        # @return [String] The type of payment instrument.
        #
        # **Example:** `Visa`
        attribute?(:payment_method, String, from: "paymentMethod")
      end
    end
  end
end
