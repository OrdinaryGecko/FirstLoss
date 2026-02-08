# frozen_string_literal: true

module Fnol
  module Definitions
    FAST_TRACK_THRESHOLD = 25_000
    INVESTIGATION_PATTERN = /(fraud|inconsistent|staged)/i

    MANDATORY_FIELDS = %w[
      policyNumber
      policyholderName
      effectiveDates
      incidentDate
      incidentTime
      incidentLocation
      incidentDescription
      claimant
      contactDetails
      assetType
      assetId
      estimatedDamage
      claimType
      attachments
      initialEstimate
    ].freeze
  end
end
