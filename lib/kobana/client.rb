# frozen_string_literal: true

require_relative "base"
require_relative "validators/create_pix_charge_validator"

require "bigdecimal"

module Kobana
  class Client < Base
    BASE_URL = "https://api-sandbox.kobana.com.br/v2"

    def initialize(api_key:)
      super(api_key:, base_url: BASE_URL)
    end

    def create_pix_charge(amount:, pix_account_uid:, expire_at:, options: {})
      params = { amount:, pix_account_uid:, expire_at: }.merge(options)

      validator = Validators::CreatePixChargeValidator.new(params:)
      validated_params = validator.validate!

      request(
        method: :post,
        path: "/charge/pix",
        body: validated_params
      )
    end
  end
end
