# FirstLoss

FirstLoss is a lightweight Rails API for autonomous FNOL (First Notice of Loss) processing.

It:
- Extracts key fields from PDF/TXT files or raw text input
- Identifies missing mandatory fields
- Flags inconsistencies from LLM output
- Routes claims to the correct workflow
- Returns a short explanation for the routing decision

## Assessment Scope

This project implements the assessment brief:
- FNOL field extraction
- Missing/inconsistent field detection
- Claim routing and explanation
- JSON output in the required format

## Extracted Fields

- Policy Information: policy number, policyholder name, effective dates
- Incident Information: date, time, location, description
- Involved Parties: claimant, third parties, contact details
- Asset Details: asset type, asset ID, estimated damage
- Other Mandatory Fields: claim type, attachments, initial estimate

## Routing Rules

- Estimated damage `< 25000` -> `Fast-track`
- Any mandatory field missing -> `Manual review`
- Description contains `fraud`, `inconsistent`, or `staged` -> `Investigation Flag`
- Claim type includes `injury` -> `Specialist Queue`
- Otherwise -> `Standard Queue`

## Output Format

```json
{
  "extractedFields": {},
  "missingFields": [],
  "recommendedRoute": "",
  "reasoning": ""
}
```

## Setup Option 1: Local Ruby

### Prerequisites

- Ruby `3.4.7`
- Bundler

### Install and Run

```bash
git clone https://github.com/OrdinaryGecko/FirstLoss.git
cd FirstLoss
cp .env.example .env
bundle install
bin/rails server
```

API runs at `http://localhost:3000`.

Note: This FNOL API flow does not require application data setup before running.

## Setup Option 2: Docker Compose

### Prerequisites

- Docker
- Docker Compose

### Install and Run

```bash
git clone https://github.com/OrdinaryGecko/FirstLoss.git
cd FirstLoss
cp .env.example .env
docker compose up --build
```

API runs at `http://localhost:3000`.

## Environment Variables

Set in `.env`:

- `LLM_PROVIDER=groq`
- `GROQ_API_KEY=<your_groq_api_key>`
- `GROQ_MODEL=llama-3.1-8b-instant`

If `GROQ_API_KEY` is missing, parse requests return an LLM configuration error.

## API Endpoint

`POST /api/v1/fnol/parse`

Supports:
- JSON body with `text`
- Multipart upload with `document` (PDF/TXT)

### Example: Missing Two Mandatory Fields

Request text intentionally omits `Attachments` and `Initial Estimate`.

```bash
curl -X POST http://localhost:3000/api/v1/fnol/parse \
  -H "Content-Type: application/json" \
  -d '{"text":"Policy Number: PN-12345\nPolicyholder Name: Alex Johnson\nEffective Dates: 2025-01-01 to 2025-12-31\nIncident Date: 2025-06-15\nIncident Time: 14:30\nIncident Location: Lagos\nIncident Description: Rear-end collision on highway\nClaimant: Alex Johnson\nPhone: +2348000000000\nAsset Type: Vehicle\nAsset ID: VIN123\nEstimated Damage: n12000\nClaim Type: property"}'
```

Sample output:

```json
{
  "extractedFields": {
    "policyInformation": {
      "policyNumber": "PN-12345",
      "policyholderName": "Alex Johnson",
      "effectiveDates": {
        "start": "2025-01-01",
        "end": "2025-12-31"
      }
    },
    "incidentInformation": {
      "incidentDate": "2025-06-15",
      "incidentTime": "14:30",
      "incidentLocation": "Lagos",
      "incidentDescription": "Rear-end collision on highway"
    },
    "involvedParties": {
      "claimant": "Alex Johnson",
      "thirdParties": [],
      "contactDetails": {
        "phone": "+2348000000000",
        "email": null,
        "details": null
      }
    },
    "assetDetails": {
      "assetType": "Vehicle",
      "assetId": "VIN123",
      "estimatedDamage": "n12000"
    },
    "otherMandatoryFields": {
      "claimType": "property",
      "attachments": null,
      "initialEstimate": null
    }
  },
  "missingFields": [
    "attachments",
    "initialEstimate"
  ],
  "recommendedRoute": "Manual review",
  "reasoning": "Missing fields: attachments, initialEstimate."
}
```

### Example: File Upload

```bash
curl -X POST http://localhost:3000/api/v1/fnol/parse \
  -F "document=@/path/to/fnol.pdf"
```

## Tests

```bash
bin/rails test
```
