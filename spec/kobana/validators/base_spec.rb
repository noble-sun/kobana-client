# frozen_string_literal: true

require "spec_helper"

RSpec.describe Kobana::Validators::Base do
  describe "validation using TestValidator" do
    describe "#validate!" do
      it "successfully validates fields" do
        params = { state: "SP", ddd: 11 }
        validator = Kobana::Validators::TestValidator.new(params:)

        result = validator.validate!

        expect(result).to eq(params)
      end

      context "when there are required fields" do
        it "raises error when field is not present" do
          params = {}
          validator = Kobana::Validators::TestValidator.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: state"
          )
        end

        it "raises error when field is nil" do
          params = { state: nil }
          validator = Kobana::Validators::TestValidator.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: state"
          )
        end

        context "when type is specified" do
          it "raises error when type doesn't match" do
            params = { state: 0o1 }
            validator = Kobana::Validators::TypeTestValidator.new(params:)

            expect { validator.validate! }.to raise_error(
              ArgumentError, "Field state must be a String, got Integer"
            )
          end
        end

        context "when format is specified" do
          it "raises error when format doesn't match" do
            params = { state: "São Paulo" }
            validator = Kobana::Validators::FormatTestValidator.new(params:)

            expect { validator.validate! }.to raise_error(
              ArgumentError, "Field state has invalid format"
            )
          end
        end

        context "when allowed_values is specified" do
          it "raises error when value isn't included" do
            params = { state: "ZZ" }
            validator = Kobana::Validators::AllowedValuesTestValidator.new(params:)

            expect { validator.validate! }.to raise_error(
              ArgumentError, "Field state must be one of: #{Kobana::Validators::BRAZIL_STATES.join(", ")}"
            )
          end
        end
      end

      context "when there are optional fields" do
        context "when field is not present" do
          it "don't raise error" do
            params = { state: "SP" }
            validator = Kobana::Validators::TestValidator.new(params:)

            expect { validator.validate! }.not_to raise_error
          end
        end

        context "when field is present" do
          context "when type is specified" do
            it "raises error when type doesn't match" do
              params = { state: "SP", ddd: "aa" }
              validator = Kobana::Validators::TypeTestValidator.new(params:)

              expect { validator.validate! }.to raise_error(
                ArgumentError, "Field ddd must be a Integer, got String"
              )
            end
          end

          context "when format is specified" do
            it "raises error when format doesn't match" do
              params = { state: "SP", ddd: 123 }
              validator = Kobana::Validators::FormatTestValidator.new(params:)

              expect { validator.validate! }.to raise_error(
                ArgumentError, "Field ddd has invalid format"
              )
            end
          end

          context "when allowed_values is specified" do
            it "raises error when value isn't included" do
              params = { state: "SP", ddd: 0o1 }
              validator = Kobana::Validators::AllowedValuesTestValidator.new(params:)

              expect { validator.validate! }.to raise_error(
                ArgumentError, "Field ddd must be one of: #{Kobana::Validators::BRAZIL_DDDS.join(", ")}"
              )
            end
          end
        end
      end
    end
  end
end
