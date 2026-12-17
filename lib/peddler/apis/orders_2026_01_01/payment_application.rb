# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # The customer's payment application for an order item, including how they want to pay (such as `CASH`, `FINANCE`,
      # or `LEASE`) and information about each applicant. Only available for orders in the Amazon Autos program.
      PaymentApplication = Structure.new do
        # @return [Array<Applicant>] The list of applicants on the payment application, including personally
        #   identifiable information (PII) such as name, email address, phone number, and address.
        attribute?(:applicants, [Applicant])

        # @return [PaymentPreferences] The customer's preferred payment type and terms for this order item, such as the
        #   finance amount, initial payment, and total amount payable. These are the preferences the customer stated at
        #   checkout, not terms approved by a lender.
        attribute?(:payment_preferences, PaymentPreferences, from: "paymentPreferences")
      end
    end
  end
end
