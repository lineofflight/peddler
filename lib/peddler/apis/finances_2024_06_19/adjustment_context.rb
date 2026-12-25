# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # Additional information about an adjustment or reimbursement.
      AdjustmentContext = Structure.new do
        # The identifier of the adjustment or reimbursement.
        attribute?(:adjustment_id, String, from: "adjustmentId")

        # The identifier of the claim that led to the reimbursement, such as a SAFE-T claim or an Amazon Shipping claim.
        attribute?(:claim_id, String, from: "claimId")

        # The reason code for the adjustment.
        attribute?(:reason_code, String, from: "reasonCode")

        # The description of the reason code.
        attribute?(:reason_description, String, from: "reasonDescription")
      end
    end
  end
end
