# frozen_string_literal: true

module Fnol
  module Validation
    def self.parse_money(value)
      cleaned = value.to_s.gsub(/[^\d\.]/, "")
      return nil if cleaned.empty?

      Float(cleaned)
    rescue ArgumentError
      nil
    end

    def self.missing_fields(extracted)
      flattened = flatten_fields(extracted)

      Definitions::MANDATORY_FIELDS.filter do |field|
        value = flattened[field]
        missing_value?(field, value)
      end
    end

    def self.flatten_fields(extracted)
      {
        "policyNumber" => extracted.dig(:policyInformation, :policyNumber),
        "policyholderName" => extracted.dig(:policyInformation, :policyholderName),
        "effectiveDates" => extracted.dig(:policyInformation, :effectiveDates),
        "incidentDate" => extracted.dig(:incidentInformation, :incidentDate),
        "incidentTime" => extracted.dig(:incidentInformation, :incidentTime),
        "incidentLocation" => extracted.dig(:incidentInformation, :incidentLocation),
        "incidentDescription" => extracted.dig(:incidentInformation, :incidentDescription),
        "claimant" => extracted.dig(:involvedParties, :claimant),
        "contactDetails" => extracted.dig(:involvedParties, :contactDetails),
        "assetType" => extracted.dig(:assetDetails, :assetType),
        "assetId" => extracted.dig(:assetDetails, :assetId),
        "estimatedDamage" => extracted.dig(:assetDetails, :estimatedDamage),
        "claimType" => extracted.dig(:otherMandatoryFields, :claimType),
        "attachments" => extracted.dig(:otherMandatoryFields, :attachments),
        "initialEstimate" => extracted.dig(:otherMandatoryFields, :initialEstimate)
      }
    end

    def self.missing_value?(field, value)
      return true if blank?(value)

      return missing_effective_dates?(value) if field == "effectiveDates"
      return missing_contact_details?(value) if field == "contactDetails"
      return true if field == "attachments" && attachment_missing?(value)

      false
    end

    def self.missing_effective_dates?(value)
      return true unless value.is_a?(Hash)

      blank?(value[:start]) || blank?(value[:end])
    end

    def self.missing_contact_details?(value)
      return true unless value.is_a?(Hash)

      value.values.compact.empty?
    end

    def self.attachment_missing?(value)
      normalized = value.to_s.strip.downcase
      normalized.empty? || %w[none n/a na].include?(normalized)
    end

    def self.blank?(value)
      value.nil? || value.to_s.strip.empty?
    end

    private_class_method :flatten_fields, :missing_value?, :missing_effective_dates?,
                         :missing_contact_details?, :attachment_missing?, :blank?
  end
end
