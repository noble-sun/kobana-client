# frozen_string_literal: true

require "spec_helper"
require_relative "../support/test_client"

RSpec.describe Kobana::Base do
  describe "HTTP client behavior through TestClient" do
    describe "#get_request" do
      context "with successful response" do
        it "uses default base_url on new client instance" do
          api_key = "test_api_key_123"
          client = Kobana::TestClient.new(api_key:)

          response_body = { data: { id: "123", name: "Resource" } }.to_json

          default_url = "https://api-sandbox.kobana.com.br/v2"
          stub_request(:get, "#{default_url}/resources/123")
            .with(
              headers: {
                "Accept" => "application/json",
                "Content-Type" => "application/json",
                "Authorization" => "Bearer #{api_key}"
              }
            )
            .to_return(status: 200, body: response_body)

          response = client.get_request(path: "/resources/123")

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ id: "123", name: "Resource" })
        end

        it "makes a GET request with proper headers and returns status" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key: api_key, base_url: base_url)
          response_body = { data: { id: "123", name: "Resource" } }.to_json

          stub_request(:get, "#{base_url}/resources/123")
            .with(
              headers: {
                "Accept" => "application/json",
                "Content-Type" => "application/json",
                "Authorization" => "Bearer #{api_key}"
              }
            )
            .to_return(status: 200, body: response_body)

          response = client.get_request(path: "/resources/123")

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ id: "123", name: "Resource" })
        end

        it "symbolizes response keys in body" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = '{"data":{"user_id": 789, "user_name": "Bob"}}'

          stub_request(:get, "#{base_url}/users/789")
            .to_return(status: 200, body: response_body)

          response = client.get_request(path: "/users/789")

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ user_id: 789, user_name: "Bob" })
        end

        it "includes authorization header with correct API key" do
          api_key = "secret_key_456"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:get, "#{base_url}/resources")
            .to_return(status: 200, body: {}.to_json)

          client.get_request(path: "/resources")

          expect(WebMock).to have_requested(:get, "#{base_url}/resources")
            .with(headers: { "Authorization" => "Bearer #{api_key}" })
        end

        it "handles nil response body" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:get, "#{base_url}/resources/123")
            .to_return(status: 204, body: nil)

          response = client.get_request(path: "/resources/123")

          expect(response[:status]).to eq("204")
          expect(response[:body]).to be_nil
        end
      end

      context "with query parameters" do
        it "includes query parameters in URL" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          params = { status: "active", limit: 10 }
          response_body = { data: [{ id: "1" }, { id: "2" }] }.to_json

          stub_request(:get, "#{base_url}/resources?status=active&limit=10")
            .to_return(status: 200, body: response_body)

          response = client.get_request(path: "/resources", params:)

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq([{ id: "1" }, { id: "2" }])
        end

        it "works without query parameters" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { data: { id: "123" } }.to_json

          stub_request(:get, "#{base_url}/resources/123")
            .to_return(status: 200, body: response_body)

          response = client.get_request(path: "/resources/123")

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ id: "123" })
        end

        it "properly encodes special characters in query params" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          params = { email: "test@example.com" }

          stub_request(:get, "#{base_url}/users?email=test%40example.com")
            .to_return(status: 200, body: {}.to_json)

          response = client.get_request(path: "/users", params:)

          expect(response[:status]).to eq("200")
        end
      end

      context "with invalid response" do
        it "handles invalid JSON response gracefully" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:get, "#{base_url}/resources/123")
            .to_return(status: 500, body: "Internal Server Error")

          response = client.get_request(path: "/resources/123")

          expect(response).to include(
            error: "Invalid JSON response",
            status: "500",
            body: "Internal Server Error"
          )
        end

        it "handles empty response body" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:get, "#{base_url}/resources/123")
            .to_return(status: 204, body: "")

          response = client.get_request(path: "/resources/123")

          expect(response[:status]).to eq("204")
          expect(response[:body]).to be_nil
        end
      end
    end

    describe "#post_request" do
      context "with successful response" do
        it "makes a POST request with body serialized as JSON" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "New Resource", value: 100 }
          response_body = { data: { id: "456", name: "New Resource", value: 100 } }.to_json

          stub_request(:post, "#{base_url}/resources")
            .with(
              body: data.to_json,
              headers: {
                "Accept" => "application/json",
                "Content-Type" => "application/json",
                "Authorization" => "Bearer #{api_key}"
              }
            )
            .to_return(status: 201, body: response_body)

          response = client.post_request(path: "/resources", data:)

          expect(response[:status]).to eq("201")
          expect(response[:body]).to eq({ id: "456", name: "New Resource", value: 100 })
        end

        it "includes authorization header" do
          api_key = "secret_key_456"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "Resource" }

          stub_request(:post, "#{base_url}/resources")
            .to_return(status: 201, body: {}.to_json)

          client.post_request(path: "/resources", data: data)

          expect(WebMock).to have_requested(:post, "#{base_url}/resources")
            .with(headers: { "Authorization" => "Bearer #{api_key}" })
        end

        it "sets correct content type header" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "Resource" }

          stub_request(:post, "#{base_url}/resources")
            .to_return(status: 201, body: {}.to_json)

          client.post_request(path: "/resources", data: data)

          expect(WebMock).to have_requested(:post, "#{base_url}/resources")
            .with(headers: { "Content-Type" => "application/json" })
        end
      end

      context "with different data types" do
        it "serializes nested hashes" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key: api_key, base_url: base_url)
          data = { user: { name: "Alice", age: 30 } }

          stub_request(:post, "#{base_url}/users")
            .with(body: data.to_json)
            .to_return(status: 201, body: {}.to_json)

          response = client.post_request(path: "/users", data:)

          expect(response[:status]).to eq("201")
          expect(WebMock).to have_requested(:post, "#{base_url}/users")
            .with(body: data.to_json)
        end

        it "serializes arrays" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { tags: %w[ruby rails api] }

          stub_request(:post, "#{base_url}/tags")
            .with(body: data.to_json)
            .to_return(status: 201, body: {}.to_json)

          response = client.post_request(path: "/tags", data:)

          expect(response[:status]).to eq("201")
          expect(WebMock).to have_requested(:post, "#{base_url}/tags")
            .with(body: data.to_json)
        end

        it "handles numeric values" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { price: 99.99, quantity: 5 }

          stub_request(:post, "#{base_url}/orders")
            .with(body: data.to_json)
            .to_return(status: 201, body: {}.to_json)

          response = client.post_request(path: "/orders", data:)

          expect(response[:status]).to eq("201")
          expect(WebMock).to have_requested(:post, "#{base_url}/orders")
            .with(body: data.to_json)
        end
      end
    end

    describe "#put_request" do
      context "with successful response" do
        it "makes a PUT request to update a resource" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "Updated Resource" }
          response_body = { data: { id: "123", name: "Updated Resource" } }.to_json

          stub_request(:put, "#{base_url}/resources/123")
            .with(body: data.to_json)
            .to_return(status: 200, body: response_body)

          response = client.put_request(path: "/resources/123", data:)

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ id: "123", name: "Updated Resource" })
        end

        it "includes proper headers" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { status: "active" }

          stub_request(:put, "#{base_url}/resources/123")
            .to_return(status: 200, body: {}.to_json)

          client.put_request(path: "/resources/123", data:)

          expect(WebMock).to have_requested(:put, "#{base_url}/resources/123")
            .with(
              headers: {
                "Accept" => "application/json",
                "Content-Type" => "application/json"
              }
            )
        end

        it "serializes body data as JSON" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "Updated", status: "inactive" }

          stub_request(:put, "#{base_url}/resources/123")
            .with(body: data.to_json)
            .to_return(status: 200, body: {}.to_json)

          response = client.put_request(path: "/resources/123", data:)

          expect(response[:status]).to eq("200")
          expect(WebMock).to have_requested(:put, "#{base_url}/resources/123")
            .with(body: data.to_json)
        end
      end
    end

    describe "#patch_request" do
      context "with successful response" do
        it "makes a PATCH request for partial update" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { name: "Partial Update" }
          response_body = { data: { id: "123", name: "Partial Update" } }.to_json

          stub_request(:patch, "#{base_url}/resources/123")
            .with(body: data.to_json)
            .to_return(status: 200, body: response_body)

          response = client.patch_request(path: "/resources/123", data:)

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ id: "123", name: "Partial Update" })
        end

        it "includes proper headers" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { status: "inactive" }

          stub_request(:patch, "#{base_url}/resources/123")
            .to_return(status: 200, body: {}.to_json)

          client.patch_request(path: "/resources/123", data:)

          expect(WebMock).to have_requested(:patch, "#{base_url}/resources/123")
            .with(
              headers: {
                "Accept" => "application/json",
                "Content-Type" => "application/json"
              }
            )
        end

        it "serializes body data as JSON" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          data = { priority: "high" }

          stub_request(:patch, "#{base_url}/tasks/456")
            .with(body: data.to_json)
            .to_return(status: 200, body: {}.to_json)

          response = client.patch_request(path: "/tasks/456", data:)

          expect(response[:status]).to eq("200")
          expect(WebMock).to have_requested(:patch, "#{base_url}/tasks/456")
            .with(body: data.to_json)
        end
      end
    end

    describe "#delete_request" do
      context "with successful response" do
        it "makes a DELETE request" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 204, body: "")

          response = client.delete_request(path: "/resources/123")

          expect(response[:status]).to eq("204")
          expect(response[:body]).to be_nil
        end

        it "includes authorization header" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 204, body: { status: 204 }.to_json)

          client.delete_request(path: "/resources/123")

          expect(WebMock).to have_requested(:delete, "#{base_url}/resources/123")
            .with(headers: { "Authorization" => "Bearer test_api_key_123" })
        end

        it "includes proper accept header" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 204, body: "")

          client.delete_request(path: "/resources/123")

          expect(WebMock).to have_requested(:delete, "#{base_url}/resources/123")
            .with(headers: { "Accept" => "application/json" })
        end
      end

      context "with response body" do
        it "parses JSON response from delete" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 200, data: { message: "Resource deleted" } }.to_json

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 200, body: response_body)

          response = client.delete_request(path: "/resources/123")

          expect(response[:status]).to eq("200")
          expect(response[:body]).to eq({ message: "Resource deleted" })
        end

        it "handles empty string response" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 204, body: "")

          response = client.delete_request(path: "/resources/123")

          expect(response[:status]).to eq("204")
          expect(response[:body]).to be_nil
        end

        it "handles nil response body" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          stub_request(:delete, "#{base_url}/resources/123")
            .to_return(status: 204, body: nil)

          response = client.delete_request(path: "/resources/123")

          expect(response[:status]).to eq("204")
          expect(response[:body]).to be_nil
        end
      end
    end

    describe "error handling" do
      context "with unsupported HTTP methods" do
        it "raises error for unsupported HTTP method" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          expect { client.request(method: :options, path: "/resources") }
            .to raise_error(ArgumentError, /Unsupported HTTP method: options/)
        end

        it "raises error for HEAD method" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)

          expect { client.request(method: :head, path: "/resources") }
            .to raise_error(ArgumentError, /Unsupported HTTP method: head/)
        end
      end

      context "with different HTTP error responses" do
        it "handles 404 not found" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 404, errors: [{ code: "not_found" }] }.to_json

          stub_request(:get, "#{base_url}/resources/999")
            .to_return(status: 404, body: response_body)

          response = client.get_request(path: "/resources/999")

          expect(response[:status]).to eq("404")
          expect(response[:errors]).to include(a_hash_including(:code))
        end

        it "handles 401 unauthorized" do
          api_key = "invalid_key"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 401, errors: [{ code: "unauthorized" }] }.to_json

          stub_request(:get, "#{base_url}/resources")
            .to_return(status: 401, body: response_body)

          response = client.get_request(path: "/resources")

          expect(response[:status]).to eq("401")
          expect(response[:errors]).to include(a_hash_including(:code))
        end

        it "handles 403 forbidden" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 403, errors: [{ code: "forbidden" }] }.to_json

          stub_request(:get, "#{base_url}/admin")
            .to_return(status: 403, body: response_body)

          response = client.get_request(path: "/admin")

          expect(response[:status]).to eq("403")
          expect(response[:errors]).to include(a_hash_including(:code))
        end

        it "handles 422 unprocessable entity" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 422, errors: [{ code: "validation_error" }] }.to_json

          stub_request(:post, "#{base_url}/resources")
            .to_return(status: 422, body: response_body)

          response = client.post_request(path: "/resources", data: {})

          expect(response[:status]).to eq("422")
          expect(response[:errors]).to include(a_hash_including(:code))
        end

        it "handles 500 internal server error" do
          api_key = "test_api_key_123"
          base_url = "https://api.example.com"
          client = Kobana::TestClient.new(api_key:, base_url:)
          response_body = { status: 500, errors: [{ code: "internal_error" }] }.to_json

          stub_request(:post, "#{base_url}/resources")
            .to_return(status: 500, body: response_body)

          response = client.post_request(path: "/resources", data: { name: "Test" })

          expect(response[:status]).to eq("500")
          expect(response[:errors]).to include(a_hash_including(:code))
        end
      end
    end
  end
end
