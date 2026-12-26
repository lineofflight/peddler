# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module Notifications
    module ListingsItemSubmissionStatusChanged
      # Notification payload data
      Payload = Structure.new do
        # Selling partner identifier, such as a merchant account or vendor code, of the affected listings item.
        attribute(:seller_id, String, null: false, from: "SellerId")

        # Identifier of the affected listings item.
        attribute(:sku, String, null: false, from: "Sku")

        # Identifier of the listings item submission.
        attribute(:submission_id, String, null: false, from: "SubmissionId")

        # The status of the listings item submission. Known values: `COMPLETE`, `FAILED`.
        attribute(:submission_status, String, null: false, from: "SubmissionStatus")

        # Amazon marketplace identifiers of the affected listings item.
        attribute?(:marketplace_ids, [String], from: "MarketplaceIds")
      end
    end
  end
end
