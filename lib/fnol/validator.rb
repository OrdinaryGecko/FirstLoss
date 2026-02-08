# frozen_string_literal: true

module Fnol
  class Validator
    REQUIRED_TOP_LEVEL = %i[
      policyInformation
      incidentInformation
      involvedParties
      assetDetails
      otherMandatoryFields
    ].freeze

    def self.validate(extracted_fields)
      new(extracted_fields).validate
    end

    def initialize(extracted_fields)
      @extracted_fields = extracted_fields
    end

    def validate
      errors = []

      unless @extracted_fields.is_a?(Hash)
        return [ "Extracted fields must be an object" ]
      end

      REQUIRED_TOP_LEVEL.each do |key|
        errors << "Missing section #{key}" unless @extracted_fields.key?(key)
      end

      errors
    end
  end
end
