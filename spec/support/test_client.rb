# frozen_string_literal: true

module Kobana
  class TestClient < Base
    def get_request(path:, params: {})
      request(method: :get, path:, params:)
    end

    def post_request(path:, data:)
      request(method: :post, body: data, path:)
    end

    def put_request(path:, data:)
      request(method: :put, body: data, path:)
    end

    def patch_request(path:, data:)
      request(method: :patch, body: data, path:)
    end

    def delete_request(path:)
      request(method: :delete, path:)
    end
  end
end
