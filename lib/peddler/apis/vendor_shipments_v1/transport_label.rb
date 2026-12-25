# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"
require "time"

module Peddler
  module APIs
    module VendorShipmentsV1
      # A list of one or more ShipmentLabels.
      TransportLabel = Structure.new do
        # Date on which label is created.
        attribute?(:label_create_date_time, Time, from: "labelCreateDateTime")

        # Indicates the label data,format and type associated .
        attribute?(:label_data, [LabelData], from: "labelData")

        # Indicates the shipment information, including warehouse and business reference details such as the Amazon
        # reference number (ARN), selling party details, and vendor warehouse details.
        attribute?(:shipment_information, ShipmentInformation, from: "shipmentInformation")
      end
    end
  end
end
