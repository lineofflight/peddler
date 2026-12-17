# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class VendorShipmentsV1
      # The pagination elements required to retrieve the remaining data.
      Pagination = Structure.new do
        # @return [String] A generated string used to pass information to your next request. If `nextToken` is returned,
        #   pass the value of the `nextToken` to the next request. If `nextToken` is not returned, there are no more
        #   shipment items to return.
        attribute?(:next_token, String, from: "nextToken")
      end
    end
  end
end
