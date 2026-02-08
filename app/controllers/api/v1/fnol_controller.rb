# frozen_string_literal: true

module Api
  module V1
    class FnolController < ApplicationController
      def create
        text = Document::TextExtractor.extract(params)
        unless Llm::Processor.enabled?
          return render json: { error: "LLM provider not configured. Set LLM_PROVIDER and API key." }, status: :unprocessable_entity
        end

        result = Llm::Processor.process(text: text)

        render json: result
      rescue Document::TextExtractor::MissingInput => e
        render json: { error: e.message }, status: :bad_request
      rescue StandardError => e
        render json: { error: e.message }, status: :bad_gateway
      end
    end
  end
end
