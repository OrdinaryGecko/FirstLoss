# frozen_string_literal: true

require "json"

module Llm
  class Extractor
    def self.extract(text:)
      new(text).extract
    end

    def initialize(text)
      @text = text.to_s
    end

    def extract
      provider = Llm::Processor.provider_from_env
      raise "No LLM provider configured" unless provider
      raise "Unsupported LLM provider: #{provider}" unless provider == "groq"

      response = groq_client.chat(
        messages: groq_messages,
        response_format: { type: "json_object" }
      )

      content = response.dig("choices", 0, "message", "content")
      raise "LLM response missing content" if content.to_s.strip.empty?

      JSON.parse(content)
    end

    private

    def groq_api_key
      ENV.fetch("GROQ_API_KEY")
    end

    def groq_model
      ENV.fetch("GROQ_MODEL", "llama-3.1-8b-instant")
    end

    def groq_client
      Llm::GroqClient.new(api_key: groq_api_key, model: groq_model)
    end

    def groq_messages
      [
        {
          role: "system",
          content: "Extract FNOL fields and true inconsistencies only. An inconsistency is a direct contradiction between extracted fields and the narrative (e.g., time mismatch, future date vs report context, severity vs damage amount). Do NOT flag missing data, formatting issues, or subjective completeness. If unsure, return an empty inconsistencies list. Return only JSON, no markdown. Use this schema: #{schema_for_prompt}"
        },
        {
          role: "user",
          content: @text
        }
      ]
    end

    def schema_for_prompt
      {
        extractedFields: {
          policyInformation: {
            policyNumber: "string or null",
            policyholderName: "string or null",
            effectiveDates: { start: "string or null", end: "string or null" }
          },
          incidentInformation: {
            incidentDate: "string or null",
            incidentTime: "string or null",
            incidentLocation: "string or null",
            incidentDescription: "string or null"
          },
          involvedParties: {
            claimant: "string or null",
            thirdParties: [ "string" ],
            contactDetails: { phone: "string or null", email: "string or null", details: "string or null" }
          },
          assetDetails: {
            assetType: "string or null",
            assetId: "string or null",
            estimatedDamage: "string or null"
          },
          otherMandatoryFields: {
            claimType: "string or null",
            attachments: "string or null",
            initialEstimate: "string or null"
          }
        },
        inconsistencies: [ "string" ]
      }.to_json
    end
  end
end
