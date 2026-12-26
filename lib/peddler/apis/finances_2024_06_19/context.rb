# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module Finances20240619
      # Additional information about the item.
      Context = Structure.new do
        # The type of context.
        attribute(:context_type, String, null: false, from: "contextType")

        # The identifier of the adjustment or reimbursement.
        attribute?(:adjustment_id, String, from: "adjustmentId")

        # The Amazon Standard Identification Number (ASIN) of the item.
        attribute?(:asin, String)

        # The sales channel for the transaction.
        attribute?(:channel, String)

        # The identifier of the claim that led to the reimbursement, such as a SAFE-T claim or an Amazon Shipping claim.
        attribute?(:claim_id, String, from: "claimId")

        # The deferral policy applied to the transaction.
        #
        # **Examples:** `B2B` (invoiced orders), `DD7` (delivery date policy)
        attribute?(:deferral_reason, String, from: "deferralReason")

        # The end time of the transaction.
        attribute?(:end_time, String, from: "endTime")

        # The fulfillment network of the item.
        attribute?(:fulfillment_network, String, from: "fulfillmentNetwork")

        # The release date of the transaction.
        attribute?(:maturity_date, String, from: "maturityDate")

        # **Deprecated.** Not returned. The order type of the transaction.
        attribute?(:order_type, String, from: "orderType")

        # **Deprecated.** Not returned. The date of the payment.
        attribute?(:payment_date, String, from: "paymentDate")

        # **Deprecated.** Not returned. Use `payments[].paymentMethod`. The method of payment.
        attribute?(:payment_method, String, from: "paymentMethod")

        # **Deprecated.** Not returned. The reference number of the payment.
        attribute?(:payment_reference, String, from: "paymentReference")

        # **Deprecated.** Not returned. The type of payment.
        attribute?(:payment_type, String, from: "paymentType")

        # The payment instruments that were charged for the transaction. There is one entry per instrument.
        attribute?(:payments, [Payment])

        # The promotions that are applied, with their details.
        attribute?(:promotions, [Promotion])

        # The Amazon-defined identifier of the solution provider.
        attribute?(:provider_id, String, from: "providerId")

        # The quantity of the item shipped.
        attribute?(:quantity_shipped, Integer, from: "quantityShipped")

        # The reason code for the adjustment.
        attribute?(:reason_code, String, from: "reasonCode")

        # The description of the reason code.
        attribute?(:reason_description, String, from: "reasonDescription")

        # The order identifier that the seller assigned to the order.
        attribute?(:seller_order_id, String, from: "sellerOrderId")

        # The seller's store name where the payment event occurred.
        attribute?(:seller_store_name, String, from: "sellerStoreName")

        # The Stock Keeping Unit (SKU) of the item.
        attribute?(:sku, String)

        # The start time of the transaction.
        attribute?(:start_time, String, from: "startTime")

        # The store name associated with the transaction. Known values: `AMAZON_HAUL`, `AMAZON_FBA_FROM_ORIGIN`.
        attribute?(:store_name, String, from: "storeName")
      end
    end
  end
end
