# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Orders20260101
      # Information about an applicant on a payment application.
      Applicant = Structure.new do
        # The role of the applicant on the payment application.
        #
        # - `PRIMARY`: The primary applicant.
        # - `CO_APPLICANT`: The co-applicant.
        #
        # **Possible values**: `PRIMARY`, `CO_APPLICANT`
        attribute(:type, String, null: false)

        # The address of the applicant.
        attribute?(:address, CustomerAddress)

        # The email address of the applicant.
        attribute?(:email, String)

        # The first name of the applicant.
        attribute?(:first_name, String, from: "firstName")

        # The last name of the applicant.
        attribute?(:last_name, String, from: "lastName")

        # The middle name of the applicant.
        attribute?(:middle_name, String, from: "middleName")

        # The phone number of the applicant, including the country calling code (for example, `+447700900000`).
        attribute?(:phone, String)
      end
    end
  end
end
