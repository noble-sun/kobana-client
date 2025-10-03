# frozen_string_literal: true

require_relative "base"
require_relative "validators/create_pix_charge_validator"

require "bigdecimal"

module Kobana
  ##
  # Client oficial para integração com a API da Kobana.
  #
  # Essa classe herda de {Kobana::Base} e expõe métodos de alto nível
  # para interagir com os endpoints da API, encapsulando:
  #
  # - Autenticação via API key.
  # - Montagem e envio de requisições.
  # - Validação de payloads antes do envio (via validators).
  # - Parsing das respostas JSON em Hash simbolizado.
  #
  # === Exemplo de uso
  #
  #   client = Kobana::Client.new(api_key: "SUA_API_KEY", base_url: "http://localhost:3000")
  #
  #   response = client.create_pix_charge(
  #     amount: 199.88,
  #     pix_account_uid: "abc123",
  #     expire_at: "2025-10-10T15:30:00Z",
  #     options: {
  #       description: "Pagamento de teste",
  #       payer_cpf: "12345678900"
  #     }
  #   )
  #
  # === Exemplo de uso 2
  #
  #   client = Kobana::Client.new(api_key: "SUA_API_KEY", base_url: "http://localhost:3000")
  #
  #   response = client.create_pix_charge(
  #     amount: 111,
  #     pix_account_uid: "abc123",
  #     expire_at: "31-12-2000"
  #   )
  #
  class Client < Base
    def initialize(api_key:, base_url:)
      super(api_key:, base_url:)
    end

    ##
    # Cria uma cobrança Pix.
    #
    # Este método valida os parâmetros localmente antes de enviar
    # a requisição ao endpoint `/charge/pix`.
    #
    # @param amount [Numeric] Valor da cobrança.
    # @param pix_account_uid [String] UID da conta Pix cadastrada na Kobana.
    # @param expire_at [String] Data/hora de expiração da cobrança.
    # @param options [Hash] Campos opcionais (ex: :description, :payer_cpf, etc.).
    #
    # @return [Hash] Resposta parseada da API.
    # @raise [ArgumentError] Se os parâmetros não forem válidos.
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
