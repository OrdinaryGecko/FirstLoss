# frozen_string_literal: true

module Llm
  class Processor
    def self.enabled?
      provider_from_env.present?
    end

    def self.provider_from_env
      provider = ENV["LLM_PROVIDER"].to_s.strip.downcase
      return provider if provider.present?

      return "groq" if ENV["GROQ_API_KEY"].to_s.strip != ""

      nil
    end

    def self.process(text:)
      new(text).process
    end

    def initialize(text)
      @text = text
    end

    def process
      raw = Llm::Extractor.extract(text: @text)
      extracted = deep_symbolize(raw.fetch("extractedFields"))
      inconsistencies = extract_inconsistencies(raw)
      result = Fnol::Processor.process_extracted(extracted, inconsistencies: inconsistencies)

      validation_errors = Fnol::Validator.validate(extracted)
      return result if validation_errors.empty?

      result[:missingFields] = (result[:missingFields] + validation_errors).uniq
      result[:recommendedRoute] = "Manual review"
      result[:reasoning] = "LLM output failed validation: #{validation_errors.join(", ")}."

      result
    rescue StandardError => e
      raise "LLM extraction failed: #{e.message}"
    end

    private

    def extract_inconsistencies(raw)
      list = raw["inconsistencies"]
      return [] unless list.is_a?(Array)

      list.filter_map do |item|
        text = inconsistency_text(item)
        next nil if text.empty?

        text
      end
    end

    def inconsistency_text(item)
      return item.to_s.strip unless item.is_a?(Hash)

      normalized = item.transform_keys(&:to_s)
      normalized["reason"].to_s.strip
    end

    def deep_symbolize(value)
      case value
      when Hash
        value.each_with_object({}) do |(key, val), acc|
          acc[key.to_sym] = deep_symbolize(val)
        end
      when Array
        value.map { |item| deep_symbolize(item) }
      else
        value
      end
    end
  end
end
