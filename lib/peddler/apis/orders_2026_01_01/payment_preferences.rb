# frozen_string_literal: true

# This file is generated. Do not edit.

require "structure"

module Peddler
  module APIs
    class Orders20260101
      # The customer's preferred payment type and payment terms for an order item. These are the preferences the
      # customer stated at checkout, not terms approved by a lender.
      PaymentPreferences = Structure.new do
        # @return [String] The customer's preferred way to pay for the item.
        #
        # - `CASH`: The customer pays for the purchase in full without a lender. Only `paymentType` is returned.
        #   Available in the US and UK.
        # - `HP` (Hire Purchase): The customer pays an initial deposit, followed by fixed monthly installments over an
        #   agreed term. Ownership transfers to the customer after the final payment. Available in the UK.
        # - `PCP` (Personal Contract Purchase): The customer pays smaller monthly installments than with `HP`, followed
        #   by a larger final payment at the end of the term. At the end of the term, the customer can pay the final
        #   payment to keep the vehicle, return the vehicle, or put any equity toward a new purchase. Available in the
        #   UK.
        # - `FINANCE`: The customer makes fixed payments over an agreed term. Ownership transfers to the customer after
        #   the final payment. Available in the US.
        # - `LEASE`: The customer pays to use the vehicle over an agreed term and returns it at the end. Ownership
        #   doesn't transfer. Available in the US.
        #
        # **Possible values**: `CASH`, `HP`, `PCP`, `FINANCE`, `LEASE`
        attribute(:payment_type, String, null: false, from: "paymentType")

        # @return [UsageMeasurement] The contracted annual usage allowance. Present only when `paymentType` is `PCP` or
        #   `LEASE`.
        attribute?(:annual_allowed_usage, UsageMeasurement, from: "annualAllowedUsage")

        # @return [String] The annual percentage rate (APR) applied to this specific order, expressed as a decimal
        #   string (for example, `6.9`).
        attribute?(:customer_annual_percent_rate, String, from: "customerAnnualPercentRate")

        # @return [Money] The value of the vehicle at the end of the contract. For `PCP`, this is the Guaranteed Future
        #   Value (GFV), the optional final balloon payment the customer can pay to take ownership of the vehicle. For
        #   `LEASE`, this is the residual value of the vehicle at the end of the lease. Present only when `paymentType`
        #   is `PCP` or `LEASE`.
        attribute?(:end_of_term_value, Money, from: "endOfTermValue")

        # @return [Money] The penalty charged per unit of usage that exceeds the contracted `annualAllowedUsage`,
        #   payable at the end of the contract. Present only when `paymentType` is `PCP` or `LEASE`.
        attribute?(:excess_usage_rate, Money, from: "excessUsageRate")

        # @return [Money] The total amount being financed after deducting the initial payment and offsetting any
        #   trade-in equity.
        attribute?(:finance_amount, Money, from: "financeAmount")

        # @return [Integer] The finance term length, in months (for example, `48`).
        attribute?(:finance_duration, Integer, from: "financeDuration")

        # @return [Money] The financing fee disclosed to the customer and applicable to the finance agreement.
        attribute?(:financing_fee_amount, Money, from: "financingFeeAmount")

        # @return [Money] The upfront cash deposit (down payment) the customer intends to pay at the point of sale.
        attribute?(:initial_payment_amount, Money, from: "initialPaymentAmount")

        # @return [String] The identifier code of the finance provider underwriting the agreement (for example,
        #   `BMWFS-UK`).
        attribute?(:lender_code, String, from: "lenderCode")

        # @return [Money] The fixed monthly installment amount payable over the finance term.
        attribute?(:monthly_payment_amount, Money, from: "monthlyPaymentAmount")

        # @return [String] The advertised annual percentage rate (APR) that at least 51% of applicants are expected to
        #   receive, as mandated by the UK Financial Conduct Authority (FCA) under the Consumer Credit (Advertisements)
        #   Regulations 2010. Expressed as a decimal string (for example, `7.4`).
        attribute?(:representative_annual_percent_rate, String, from: "representativeAnnualPercentRate")

        # @return [Money] The total cost of credit over the full finance term, including interest and all other fees
        #   specific to the finance agreement. Represents the difference between the sum of all payments and the
        #   original financed amount.
        attribute?(:total_finance_cost, Money, from: "totalFinanceCost")

        # @return [Money] The total sum the customer is obligated to repay over the full finance term, comprising the
        #   principal (financed amount), all interest charges, and any applicable fees.
        attribute?(:total_payable_amount, Money, from: "totalPayableAmount")
      end
    end
  end
end
