# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Additional information related to payments-related transactions.
      PaymentsContext = Structure.new do
        # @return [String] **Deprecated.** Not returned. The date of the payment.
        attribute?(:payment_date, String, from: "paymentDate")

        # @return [String] **Deprecated.** Not returned. Use `payments[].paymentMethod`. The method of payment.
        attribute?(:payment_method, String, from: "paymentMethod")

        # @return [String] **Deprecated.** Not returned. The reference number of the payment.
        attribute?(:payment_reference, String, from: "paymentReference")

        # @return [String] **Deprecated.** Not returned. The type of payment.
        attribute?(:payment_type, String, from: "paymentType")

        # @return [Array<Payment>] The payment instruments that were charged for the transaction. There is one entry per
        #   instrument.
        attribute?(:payments, [Payment])
      end
    end
  end
end
