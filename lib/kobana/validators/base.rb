# frozen_string_literal: true

module Kobana
  module Validators
    ##
    # Classe base para validadores de payloads de requisições da API da Kobana.
    #
    # Fornece um mecanismo genérico de validação baseado em um *schema declarativo*,
    # que deve ser definido em subclasses (ex: {Kobana::Validators::CreatePixChargeValidator}).
    #
    # O schema descreve:
    # - Campos obrigatórios e opcionais.
    # - Tipos esperados para cada campo.
    # - Formatos válidos via Regexp.
    # - Valores permitidos para campos enumerados.
    #
    # O método {#validate!} executa as regras de validação
    # e levanta erros apropriados em caso de inconsistência.
    #
    # === Definição de schema em uma subclasse
    #
    #   class ExampleValidator < Base
    #     private
    #
    #     def schema
    #       {
    #         name: required_field(type: String),
    #         age: optional_field(type: Integer, allowed_values: (0..120).to_a),
    #         email: required_field(type: String, format: /\A.+@.+\z/)
    #       }
    #     end
    #   end
    #
    # === Uso
    #
    #   params = { name: "Alice", age: 30, email: "alice@example.com" }
    #
    #   validator = ExampleValidator.new(params: params)
    #   validated = validator.validate!
    #   # => retorna { name: "Alice", age: 30, email: "alice@example.com" }
    #
    # === Validações aplicadas
    #
    # - {#validate_required}: verifica se campos obrigatórios estão presentes.
    # - {#validate_type}: garante que o valor corresponda ao tipo definido.
    # - {#validate_format}: valida strings contra uma expressão regular.
    # - {#validate_allowed_values}: assegura que o valor esteja em uma lista de permitidos.
    #
    # === Erros
    # - Levanta +ArgumentError+ se alguma validação falhar.
    #
    class Base
      VALIDATORS = %i[
        validate_required
        validate_type
        validate_format
        validate_allowed_values
      ].freeze

      def initialize(params:)
        @params = params
      end

      ##
      # Executa todas as validações definidas no {#schema}.
      #
      # @return [Hash] os parâmetros validados
      # @raise [ArgumentError] se algum campo falhar na validação
      def validate!
        schema.each do |field_name, field_rules|
          value = @params[field_name]
          VALIDATORS.each { |validator| send(validator, field_name, field_rules, value) }
        end

        @params
      end

      private

      ##
      # Deve ser sobrescrito pelas subclasses para definir o schema.
      #
      # @return [Hash] mapeamento de campos para suas regras de validação
      def schema
        {}
      end

      ##
      # Define um campo obrigatório no schema.
      #
      # @param type [Class] Tipo esperado do campo
      # @param format [Regexp, nil] Expressão regular para validar formato
      # @param allowed_values [Array, nil] Lista de valores permitidos
      # @return [Hash] Regras do campo
      def required_field(type:, format: nil, allowed_values: nil)
        { type:, required: true, format:, allowed_values: }
      end

      ##
      # Define um campo opcional no schema.
      #
      # @param type [Class] Tipo esperado do campo
      # @param format [Regexp, nil] Expressão regular para validar formato
      # @param allowed_values [Array, nil] Lista de valores permitidos
      # @return [Hash] Regras do campo
      def optional_field(type:, format: nil, allowed_values: nil)
        { type:, required: false, format:, allowed_values: }
      end

      def validate_required(field, rules, value)
        return unless rules[:required]

        missing_required = !@params.key?(field) || value.nil?
        raise ArgumentError, "Missing required field: #{field}" if missing_required
      end

      def validate_type(field, rules, value)
        return unless value && rules[:type]

        invalid_type = !value.is_a?(rules[:type])
        raise ArgumentError, "Field #{field} must be a #{rules[:type]}, got #{value.class}" if invalid_type
      end

      def validate_format(field, rules, value)
        return unless value && rules[:format]

        invalid_format = value.to_s !~ rules[:format]
        raise ArgumentError, "Field #{field} has invalid format" if invalid_format
      end

      def validate_allowed_values(field, rules, value)
        return unless value && rules[:allowed_values]

        invalid_value = !rules[:allowed_values].include?(value)
        raise ArgumentError, "Field #{field} must be one of: #{rules[:allowed_values].join(", ")}" if invalid_value
      end
    end
  end
end
