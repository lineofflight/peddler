# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module Notifications
    module ListingsItemSubmissionStatusChanged
      # Notification payload data
      Payload = Structure.new do
        # @return [String] Selling partner identifier, such as a merchant account or vendor code, of the affected
        #   listings item.
        attribute(:seller_id, String, null: false, from: "SellerId")

        # @return [String] Identifier of the affected listings item.
        attribute(:sku, String, null: false, from: "Sku")

        # @return [String] Identifier of the listings item submission.
        attribute(:submission_id, String, null: false, from: "SubmissionId")

        # @return [String] The status of the listings item submission. Known values: `COMPLETE`, `FAILED`.
        attribute(:submission_status, String, null: false, from: "SubmissionStatus")

        # @return [Array<String>] Amazon marketplace identifiers of the affected listings item.
        attribute?(:marketplace_ids, [String], from: "MarketplaceIds")
      end
    end
  end
end
