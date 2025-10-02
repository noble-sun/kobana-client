# frozen_string_literal: true

module Kobana
  module Validators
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

      def validate!
        schema.each do |field_name, field_rules|
          value = @params[field_name]
          VALIDATORS.each { |validator| send(validator, field_name, field_rules, value) }
        end

        @params
      end

      private

      def schema
        {}
      end

      def required_field(type:, format: nil, allowed_values: nil)
        { type:, required: true, format:, allowed_values: }
      end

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

        invalid_format = value !~ rules[:format]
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
