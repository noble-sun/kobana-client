# frozen_string_literal: true

require_relative "base"

module Kobana
  module Validators
    class CreatePixChargeValidator < Base
      private

      def schema
        {
          amount: required_field(type: Numeric),
          pix_account_uid: required_field(type: String),
          expire_at: required_field(type: String)
        }
      end
    end
  end
end
