# frozen_string_literal: true

require "test_helper"

class Fnol::ProcessorTest < ActiveSupport::TestCase
  def build_extracted(overrides = {})
    base = {
      policyInformation: {
        policyNumber: "PN-12345",
        policyholderName: "Alex Johnson",
        effectiveDates: { start: "2025-01-01", end: "2025-12-31" }
      },
      incidentInformation: {
        incidentDate: "2025-06-15",
        incidentTime: "14:30",
        incidentLocation: "Lagos",
        incidentDescription: "Rear-end collision on highway."
      },
      involvedParties: {
        claimant: "Alex Johnson",
        thirdParties: [],
        contactDetails: { phone: "+2348000000000", email: nil, details: nil }
      },
      assetDetails: {
        assetType: "Vehicle",
        assetId: "VIN123",
        estimatedDamage: "n12,000"
      },
      otherMandatoryFields: {
        claimType: "property",
        attachments: "Photos, Police report",
        initialEstimate: "n10,000"
      }
    }

    deep_merge(base, overrides)
  end

  def deep_merge(base, overrides)
    base.merge(overrides) do |_, base_value, override_value|
      if base_value.is_a?(Hash) && override_value.is_a?(Hash)
        deep_merge(base_value, override_value)
      else
        override_value
      end
    end
  end

  test "routes to fast-track when damage is below threshold" do
    extracted = build_extracted(assetDetails: { estimatedDamage: "n20,000" })
    result = Fnol::Processor.process_extracted(extracted)

    assert_equal "Fast-track", result[:recommendedRoute]
    assert_includes result[:reasoning], "below n25000.00"
  end

  test "routes to manual review when mandatory field missing" do
    extracted = build_extracted(otherMandatoryFields: { attachments: nil })
    result = Fnol::Processor.process_extracted(extracted)

    assert_equal "Manual review", result[:recommendedRoute]
    assert_includes result[:missingFields], "attachments"
  end

  test "routes to investigation when description has keywords" do
    extracted = build_extracted(incidentInformation: { incidentDescription: "Possible staged incident" })
    result = Fnol::Processor.process_extracted(extracted)

    assert_equal "Investigation Flag", result[:recommendedRoute]
  end

  test "routes to specialist queue for injury claims" do
    extracted = build_extracted(otherMandatoryFields: { claimType: "bodily injury" })
    result = Fnol::Processor.process_extracted(extracted)

    assert_equal "Specialist Queue", result[:recommendedRoute]
  end
end
