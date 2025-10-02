# frozen_string_literal: true

require "net/http"
require "json"

module Kobana
  class Base
    def initialize(api_key:, base_url:)
      @api_key  = api_key
      @base_url = base_url
    end

    def request(method:, path:, body: nil, params: {})
      uri = URI("#{@base_url}#{path}")
      uri.query = URI.encode_www_form(params) if params.any?

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true

      request = build_request(method:, uri:, body:)

      response = http.request(request)
      parse_response(response)
    end

    private

    def parse_response(response)
      JSON.parse(response.body, symbolize_names: true)
    rescue JSON::ParserError
      { error: "Invalid JSON response", status: response.code, body: response.body }
    end

    def request_method(method:)
      case method.to_s.downcase
      when "get"    then Net::HTTP::Get
      when "post"   then Net::HTTP::Post
      when "put"    then Net::HTTP::Put
      when "delete" then Net::HTTP::Delete
      else
        raise ArgumentError, "Unsupported HTTP method: #{method}"
      end
    end

    def build_request(method:, uri:, body:)
      request_klass = request_method(method:)
      request = request_klass.new(uri)

      request["accept"] = "application/json"
      request["content-type"]  = "application/json"
      request["authorization"] = "Bearer #{@api_key}"
      request.body = body.to_json if body

      request
    end
  end
end
