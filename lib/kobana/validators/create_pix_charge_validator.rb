# frozen_string_literal: true

require_relative "base"

module Kobana
  module Validators
    ##
    # Validator responsável por garantir que os parâmetros enviados
    # para a criação de uma cobrança via Pix (endpoint `/charge/pix`)
    # estejam corretos de acordo com o contrato da API da Kobana.
    #
    # Este validador herda de {Kobana::Validators::Base}, que implementa
    # a lógica de verificação de obrigatoriedade, tipos, formatos e valores
    # permitidos a partir de um schema declarativo.
    #
    # === Campos obrigatórios
    # - +amount+ [Numeric] Valor da cobrança.
    # - +pix_account_uid+ [String] Identificador único da conta Pix.
    # - +expire_at+ [String] Data e hora de expiração da cobrança.
    #
    # === Exemplo de uso
    #
    #   params = {
    #     amount: BigDecimal("199.88"),
    #     pix_account_uid: "abc123",
    #     expire_at: "2025-10-10T15:30:00Z"
    #   }
    #
    #   validator = Kobana::Validators::CreatePixChargeValidator.new(params)
    #   validated = validator.validate!
    #   # => retorna os parâmetros validados ou levanta ArgumentError
    #
    # === Erros
    # - Levanta +ArgumentError+ se algum campo obrigatório estiver ausente.
    # - Levanta +ArgumentError+ se o tipo de um campo não corresponder ao esperado.
    #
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
