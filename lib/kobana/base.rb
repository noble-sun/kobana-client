# frozen_string_literal: true

require "net/http"
require "json"

module Kobana
  ##
  # Classe base para comunicação com a API da Kobana.
  #
  # Essa classe encapsula a lógica de:
  # - Construção de requisições HTTP (GET, POST, PUT, DELETE).
  # - Configuração de headers padrão (JSON + autenticação via Bearer token).
  # - Serialização do body (JSON).
  # - Parsing da resposta em Hash com símbolos.
  #
  # Outras classes (ex: {Kobana::Client}) devem herdar desta para
  # realizar chamadas específicas a endpoints da API.
  #
  # === Exemplo de uso
  #
  #   client = Kobana::Base.new(api_key: "API_KEY")
  #   response = client.request(
  #     method: :post,
  #     path: "/charge/pix",
  #     body: { amount: 1000, pix_account_uid: "abc123", expire_at: "2025-10-10T15:30:00Z" }
  #   )
  #
  #   # response => { amount: 1000, pix_account_uid: "abc123", expire_at: "...", ... }
  #
  # === Exemplo de uso 2
  #
  #   client = Kobana::Base.new(api_key: "API_KEY", base_url: "https://api-sandbox.kobana.com.br/v2")
  #   response = client.request(
  #     method: :post,
  #     path: "/charge/pix",
  #     body: { amount: 1000, pix_account_uid: "abc123", expire_at: "2025-10-10T15:30:00Z" }
  #   )
  #
  #   # response => { amount: 1000, pix_account_uid: "abc123", expire_at: "...", ... }
  #
  class Base
    BASE_URL = "https://api-sandbox.kobana.com.br/v2"
    ##
    # @param api_key [String] Token de autenticação (Bearer) da API.base_url
    # @param base_url [String] URL base da API (ex: https://api-sandbox.kobana.com.br/v2).
    def initialize(api_key:, base_url: BASE_URL)
      @api_key  = api_key
      @base_url = base_url
    end

    ##
    # Executa uma requisição HTTP.
    #
    # @param method [Symbol, String] Método HTTP (:get, :post, :put, :delete).
    # @param path [String] Caminho do endpoint (ex: "/charge/pix").
    # @param body [Hash, nil] Payload da requisição (serializado para JSON).
    # @param params [Hash] Parâmetros de query string.
    #
    # @return [Hash] Resposta já parseada em Hash (com símbolos).
    # @raise [ArgumentError] Se o método HTTP não for suportado.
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

    ##
    # Faz o parsing da resposta HTTP em JSON.
    #
    # @param response [Net::HTTPResponse]
    # @return [Hash] Resposta parseada em Hash (simbolizado).
    # @return [Hash] Estrutura de erro se a resposta não for JSON válido.
    def parse_response(response)
      parsed_body = response.body ? JSON.parse(response.body, symbolize_names: true) : {}

      case response.code.to_i
      when 200..299 then { status: response.code, body: parsed_body[:data] }
      else { status: response.code, errors: parsed_body[:errors] }
      end
    rescue JSON::ParserError
      { error: "Invalid JSON response", status: response.code, body: response.body }
    end

    ##
    # Mapeia um método HTTP para sua classe correspondente em Net::HTTP.
    #
    # @param method [Symbol, String]
    # @return [Class<Net::HTTPRequest>]
    def request_method(method:)
      case method.to_s.downcase
      when "get"    then Net::HTTP::Get
      when "post"   then Net::HTTP::Post
      when "put"    then Net::HTTP::Put
      when "patch" then Net::HTTP::Patch
      when "delete" then Net::HTTP::Delete
      else
        raise ArgumentError, "Unsupported HTTP method: #{method}"
      end
    end

    ##
    # Constrói uma requisição HTTP com headers e body.
    #
    # @param method [Symbol, String] Método HTTP.
    # @param uri [URI] URI completa do endpoint.
    # @param body [Hash, nil] Payload a ser serializado em JSON.
    #
    # @return [Net::HTTPRequest]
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
