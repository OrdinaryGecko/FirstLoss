# frozen_string_literal: true

module Fnol
  module RoutingRules
    def self.route_for(extracted, missing, inconsistencies)
      description = extracted.dig(:incidentInformation, :incidentDescription).to_s
      claim_type = extracted.dig(:otherMandatoryFields, :claimType).to_s
      estimated_damage = Validation.parse_money(extracted.dig(:assetDetails, :estimatedDamage))

      if missing.any? || inconsistencies.any?
        details = []
        details << "Missing fields: #{missing.join(", ")}" if missing.any?
        details << "Inconsistencies: #{inconsistencies.join(", ")}" if inconsistencies.any?
        return [ "Manual review", details.join(". ") + "." ]
      end

      if description.match?(Definitions::INVESTIGATION_PATTERN)
        return [ "Investigation Flag", "Description contains investigation keywords (fraud/inconsistent/staged)." ]
      end

      if claim_type.match?(/injury/i)
        return [ "Specialist Queue", "Claim type indicates injury and requires specialist review." ]
      end

      if estimated_damage && estimated_damage < Definitions::FAST_TRACK_THRESHOLD
        return [ "Fast-track", "Estimated damage #{format_currency(estimated_damage)} is below #{format_currency(Definitions::FAST_TRACK_THRESHOLD)}." ]
      end

      [ "Standard Queue", "No escalation rules triggered; routed to standard workflow." ]
    end

    def self.format_currency(value)
      format("n%0.2f", value)
    end

    private_class_method :format_currency
  end
end
