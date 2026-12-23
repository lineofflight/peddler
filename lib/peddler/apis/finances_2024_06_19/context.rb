# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Finances20240619
      # Additional information about the item.
      Context = Structure.new do
        # @return [String] The type of context.
        attribute(:context_type, String, null: false, from: "contextType")

        # @return [String] The identifier of the adjustment or reimbursement.
        attribute?(:adjustment_id, String, from: "adjustmentId")

        # @return [String] The Amazon Standard Identification Number (ASIN) of the item.
        attribute?(:asin, String)

        # @return [String] The sales channel for the transaction.
        attribute?(:channel, String)

        # @return [String] The identifier of the claim that led to the reimbursement, such as a SAFE-T claim or an
        #   Amazon Shipping claim.
        attribute?(:claim_id, String, from: "claimId")

        # @return [String] The deferral policy applied to the transaction.
        #
        # **Examples:** `B2B` (invoiced orders), `DD7` (delivery date policy)
        attribute?(:deferral_reason, String, from: "deferralReason")

        # @return [String] The end time of the transaction.
        attribute?(:end_time, String, from: "endTime")

        # @return [String] The fulfillment network of the item.
        attribute?(:fulfillment_network, String, from: "fulfillmentNetwork")

        # @return [String] The release date of the transaction.
        attribute?(:maturity_date, String, from: "maturityDate")

        # @return [String] **Deprecated.** Not returned. The order type of the transaction.
        attribute?(:order_type, String, from: "orderType")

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

        # @return [Array<Promotion>] The promotions that are applied, with their details.
        attribute?(:promotions, [Promotion])

        # @return [String] The Amazon-defined identifier of the solution provider.
        attribute?(:provider_id, String, from: "providerId")

        # @return [Integer] The quantity of the item shipped.
        attribute?(:quantity_shipped, Integer, from: "quantityShipped")

        # @return [String] The reason code for the adjustment.
        attribute?(:reason_code, String, from: "reasonCode")

        # @return [String] The description of the reason code.
        attribute?(:reason_description, String, from: "reasonDescription")

        # @return [String] The order identifier that the seller assigned to the order.
        attribute?(:seller_order_id, String, from: "sellerOrderId")

        # @return [String] The seller's store name where the payment event occurred.
        attribute?(:seller_store_name, String, from: "sellerStoreName")

        # @return [String] The Stock Keeping Unit (SKU) of the item.
        attribute?(:sku, String)

        # @return [String] The start time of the transaction.
        attribute?(:start_time, String, from: "startTime")

        # @return [String] The store name associated with the transaction. Known values: `AMAZON_HAUL`,
        #   `AMAZON_FBA_FROM_ORIGIN`.
        attribute?(:store_name, String, from: "storeName")
      end
    end
  end
end
