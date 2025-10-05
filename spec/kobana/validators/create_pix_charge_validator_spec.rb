# frozen_string_literal: true

require "spec_helper"

RSpec.describe Kobana::Validators::CreatePixChargeValidator do
  describe "#validate!" do
    it "successfully validates params" do
      params = { amount: 199.99, pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
      validator = described_class.new(params:)

      result = validator.validate!
      expect(result).to eq(params)
    end

    context "when validating amount" do
      context "when present" do
        it "validates successfully with Integer type" do
          params = { amount: 199, pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          result = validator.validate!
          expect(result).to eq(params)
        end

        it "validates successfully with Float type" do
          params = { amount: 199.99, pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          result = validator.validate!
          expect(result).to eq(params)
        end

        it "raises error when is not Numeric type" do
          params = { amount: "123", pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Field amount must be a Numeric, got String"
          )
        end

        it "raises error when is nil" do
          params = { amount: nil, pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: amount"
          )
        end
      end

      context "when not present" do
        it "raises error" do
          params = { pix_account_uid: "uid-123", expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: amount"
          )
        end
      end
    end

    context "when validating pix_account_uid" do
      context "when present" do
        it "raises error when is not a String" do
          params = { amount: 199.99, pix_account_uid: 123_123_123, expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Field pix_account_uid must be a String, got Integer"
          )
        end

        it "raises error when is nil" do
          params = { amount: 199.99, pix_account_uid: nil, expire_at: "2000-12-31T24:59:59Z" }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: pix_account_uid"
          )
        end
      end

      it "raises error when not present" do
        params = { amount: 199.99, expire_at: "2000-12-31T24:59:59Z" }
        validator = described_class.new(params:)

        expect { validator.validate! }.to raise_error(
          ArgumentError, "Missing required field: pix_account_uid"
        )
      end
    end

    context "when validating expire_at" do
      context "when present" do
        it "raises error when is not a String" do
          params = { amount: 199, pix_account_uid: "uid-123", expire_at: 31_121_999 }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Field expire_at must be a String, got Integer"
          )
        end

        it "raises error when is nil" do
          params = { amount: 199, pix_account_uid: "uid-123", expire_at: nil }
          validator = described_class.new(params:)

          expect { validator.validate! }.to raise_error(
            ArgumentError, "Missing required field: expire_at"
          )
        end
      end

      it "raises error when not present" do
        params = { amount: 199.99, pix_account_uid: "uid-123" }
        validator = described_class.new(params:)

        expect { validator.validate! }.to raise_error(
          ArgumentError, "Missing required field: expire_at"
        )
      end
    end
  end
end
