# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # A payment instrument that was charged for a transaction.
      Payment = Structure.new do
        # The last four digits of the payment instrument.
        attribute?(:account_tail, String, from: "accountTail")

        # The type of payment instrument.
        #
        # **Example:** `Visa`
        attribute?(:payment_method, String, from: "paymentMethod")
      end
    end
  end
end
