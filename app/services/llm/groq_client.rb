# frozen_string_literal: true

require "net/http"
require "json"

module Llm
  class GroqClient
    API_URI = URI("https://api.groq.com/openai/v1/chat/completions").freeze

    def initialize(api_key:, model:)
      @api_key = api_key
      @model = model
    end

    def chat(messages:, response_format:)
      request = Net::HTTP::Post.new(API_URI)
      request["Authorization"] = "Bearer #{@api_key}"
      request["Content-Type"] = "application/json"

      request.body = {
        model: @model,
        messages: messages,
        response_format: response_format,
        temperature: 0.1
      }.to_json

      response = Net::HTTP.start(API_URI.host, API_URI.port, use_ssl: true) do |http|
        http.read_timeout = 60
        http.open_timeout = 10
        http.request(request)
      end

      parsed = JSON.parse(response.body)
      return parsed if response.is_a?(Net::HTTPSuccess)

      raise "Groq API error (#{response.code}): #{parsed["error"] || response.body}"
    end
  end
end
