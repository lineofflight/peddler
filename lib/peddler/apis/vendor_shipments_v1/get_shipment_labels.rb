# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    module VendorShipmentsV1
      # The errors response schema for the `GetShipmentLabels` operation.
      GetShipmentLabels = Structure.new do
        attribute?(:errors, [Error])

        attribute?(:payload, TransportationLabels)
      end
    end
  end
end
