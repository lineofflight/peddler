# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # Product information for an order item.
      ItemProduct = Structure.new do
        # @return [String] The Amazon Standard Identification Number (ASIN) of the item.
        attribute?(:asin, String)

        # @return [ItemCondition] Information about the physical condition and quality of the item being sold.
        attribute?(:condition, ItemCondition)

        # @return [String] The country in which the product was manufactured or produced, captured from the product
        #   offer when the order was placed. An ISO 3166-1 alpha-2 country code. For example, CN.
        attribute?(:country_of_origin, String, from: "countryOfOrigin")

        # @return [ItemCustomization] Information about any personalization or customization applied to this product.
        attribute?(:customization, ItemCustomization)

        # @return [String] The tariff classification for the product offer when the order was placed, in the
        #   nomenclature the order's marketplace uses: the World Customs Organization's Harmonized System (HS) or a
        #   country-specific extension of it, such as the US Harmonized Tariff Schedule (HTS) or Turkiye's GTIP. For
        #   example, 8518210000.
        attribute?(:harmonized_system_code, String, from: "harmonizedSystemCode")

        # @return [Array<ItemIdentifier>] Additional identifiers associated with this product.
        attribute?(:item_identifiers, [ItemIdentifier], from: "itemIdentifiers")

        # @return [ItemPrice] Pricing information for this product.
        attribute?(:price, ItemPrice)

        # @return [String] The item's seller stock keeping unit (SKU).
        attribute?(:seller_sku, String, from: "sellerSku")

        # @return [Array<String>] Unique serial numbers for products that require individual tracking, typically
        #   provided for FBA orders.
        attribute?(:serial_numbers, [String], from: "serialNumbers")

        # @return [String] The product name or title as displayed to customers in the marketplace.
        attribute?(:title, String)
      end
    end
  end
end
