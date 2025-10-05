# frozen_string_literal: true

require "spec_helper"

RSpec.describe Kobana::Client do
  describe "#initialize" do
    it "creates client with api_key and default base_url" do
      api_key = "test_api_key_123"

      client = described_class.new(api_key:)

      expect(client).to be_a(described_class)
    end

    it "creates client with api_key and base_url" do
      api_key = "test_api_key_123"
      base_url = "https://api-sandbox.kobana.com.br/v2"

      client = described_class.new(api_key:, base_url:)

      expect(client).to be_a(described_class)
    end

    it "inherits from Kobana::Base" do
      api_key = "test_api_key_123"
      base_url = "https://api-sandbox.kobana.com.br/v2"

      client = described_class.new(api_key:, base_url:)

      expect(client).to be_a(Kobana::Base)
    end
  end

  describe "#create_pix_charge" do
    context "with valid params" do
      it "creates pix charge successfully with all required fields" do
        api_key = "test_api_key_123"
        base_url = "https://api-sandbox.kobana.com.br/v2"
        client = described_class.new(api_key:, base_url:)
        amount = 199.88
        pix_account_uid = "abc123"
        # expire_at = DateTime.now + 1
        expire_at = DateTime.now + 1
        response_body = JSON.parse(
          File.read("spec/support/responses/create_pix_charge/201_created.json")
        ).to_json

        stub_request(:post, "#{base_url}/charge/pix")
          .with(
            body: { amount:, pix_account_uid:, expire_at: }.to_json,
            headers: {
              "Accept" => "application/json",
              "Content-Type" => "application/json",
              "Authorization" => "Bearer #{api_key}"
            }
          )
          .to_return(status: 201, body: response_body)

        response = client.create_pix_charge(amount:, pix_account_uid:, expire_at:)

        expect(response[:status]).to eq("201")
        expect(response[:body]).to include(
          pix_account_uid:,
          amount:,
          status: "opened",
          registration_status: "pending"
        )
      end
    end

    context "with optional params" do
      it "merges optional params with required params" do
        api_key = "test_api_key_123"
        base_url = "https://api-sandbox.kobana.com.br/v2"
        client = described_class.new(api_key:, base_url:)
        amount = 100
        pix_account_uid = "abc123"
        expire_at = DateTime.now + 1
        message = "Pay me pls"
        options = { message: }

        stub_request(:post, "#{base_url}/charge/pix")
          .to_return(status: 201, body: {}.to_json)

        client.create_pix_charge(amount:, pix_account_uid:, expire_at:, options:)

        expect(WebMock).to have_requested(:post, "#{base_url}/charge/pix")
          .with(body: hash_including(
            amount:,
            pix_account_uid:,
            expire_at: expire_at.to_s,
            message:
          ))
      end
    end

    context "with validation errors" do
      context "when required fields are missing" do
        it "raises error when amount is missing" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          pix_account_uid = "abc123"
          expire_at = DateTime.now + 1

          expect { client.create_pix_charge(pix_account_uid:, expire_at:) }
            .to raise_error(ArgumentError, "missing keyword: :amount")
        end

        it "raises error when pix_account_uid is missing" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          amount = 199.88
          expire_at = DateTime.now + 1

          expect { client.create_pix_charge(amount:, expire_at:) }
            .to raise_error(ArgumentError, "missing keyword: :pix_account_uid")
        end

        it "raises error when expire_at is missing" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          amount = 199.88
          pix_account_uid = "abc123"

          expect { client.create_pix_charge(amount:, pix_account_uid:) }
            .to raise_error(ArgumentError, "missing keyword: :expire_at")
        end
      end

      context "when field types are invalid" do
        it "raises error when amount is not Numeric" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          amount = "199.88"
          pix_account_uid = "abc123"
          expire_at = DateTime.now + 1

          expect { client.create_pix_charge(amount:, pix_account_uid:, expire_at:) }
            .to raise_error(ArgumentError, "Field amount must be a Numeric, got String")
        end

        it "raises error when pix_account_uid is not String" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          amount = 199.88
          pix_account_uid = 12_345
          expire_at = DateTime.now + 1

          expect { client.create_pix_charge(amount:, pix_account_uid:, expire_at:) }
            .to raise_error(ArgumentError, "Field pix_account_uid must be a String, got Integer")
        end

        it "raises error when expire_at is not String" do
          api_key = "test_api_key_123"
          client = described_class.new(api_key:)
          amount = 199.88
          pix_account_uid = "abc123"
          expire_at = Time.now.to_i

          expect { client.create_pix_charge(amount:, pix_account_uid:, expire_at:) }
            .to raise_error(ArgumentError, "Field expire_at must be a DateTime, got Integer")
        end
      end
    end

    context "with API error responses" do
      context "when API returns 422 Unprocessable Entity" do
        it "returns error response from API with status" do
          api_key = "test_api_key_123"
          base_url = "https://api-sandbox.kobana.com.br/v2"
          client = described_class.new(api_key:, base_url:)
          amount = 199.88
          pix_account_uid = "abc123"
          expire_at = DateTime.now + 1

          response_body = JSON.parse(
            File.read("spec/support/responses/create_pix_charge/422_unprocessable_content.json")
          ).to_json

          stub_request(:post, "#{base_url}/charge/pix")
            .to_return(status: 422, body: response_body)

          response = client.create_pix_charge(amount:, pix_account_uid:, expire_at:)

          expect(response[:status]).to eq("422")
          expect(response[:errors]).to include(a_hash_including(:code, :detail))
        end
      end

      context "when API returns 401 Unauthorized" do
        it "returns unauthorized error with status" do
          api_key = "invalid_key"
          base_url = "https://api-sandbox.kobana.com.br/v2"
          client = described_class.new(api_key:, base_url:)
          amount = 199.88
          pix_account_uid = "abc123"
          expire_at = DateTime.now + 1

          response_body = JSON.parse(
            File.read("spec/support/responses/create_pix_charge/401_unauthorized.json")
          ).to_json

          stub_request(:post, "#{base_url}/charge/pix")
            .to_return(status: 401, body: response_body)

          response = client.create_pix_charge(amount:, pix_account_uid:, expire_at:)

          expect(response[:status]).to eq("401")
          expect(response[:errors]).to include(a_hash_including(:code, :detail))
        end
      end
    end
  end
end
