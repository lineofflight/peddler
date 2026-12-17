# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Information about an applicant on a payment application.
      Applicant = Structure.new do
        # @return [String] The role of the applicant on the payment application.
        #
        # - `PRIMARY`: The primary applicant.
        # - `CO_APPLICANT`: The co-applicant.
        #
        # **Possible values**: `PRIMARY`, `CO_APPLICANT`
        attribute(:type, String, null: false)

        # @return [CustomerAddress] The address of the applicant.
        attribute?(:address, CustomerAddress)

        # @return [String] The email address of the applicant.
        attribute?(:email, String)

        # @return [String] The first name of the applicant.
        attribute?(:first_name, String, from: "firstName")

        # @return [String] The last name of the applicant.
        attribute?(:last_name, String, from: "lastName")

        # @return [String] The middle name of the applicant.
        attribute?(:middle_name, String, from: "middleName")

        # @return [String] The phone number of the applicant, including the country calling code (for example,
        #   `+447700900000`).
        attribute?(:phone, String)
      end
    end
  end
end
