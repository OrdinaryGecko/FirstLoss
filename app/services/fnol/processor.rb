# frozen_string_literal: true

module Fnol
  class Processor
    def self.process_extracted(extracted_fields, inconsistencies: [])
      new.process_extracted(extracted_fields, inconsistencies: inconsistencies)
    end

    def process_extracted(extracted, inconsistencies: [])
      missing = Fnol::Validation.missing_fields(extracted)

      route, reasoning = Fnol::RoutingRules.route_for(extracted, missing, inconsistencies)

      {
        extractedFields: extracted,
        missingFields: missing.uniq,
        recommendedRoute: route,
        reasoning: reasoning
      }
    end
  end
end
