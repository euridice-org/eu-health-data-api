// Example CapabilityStatement showing a realistic Document Access Provider deployment
// that declares actor conformance

Instance: example-capabilitystatement-document-access-provider
InstanceOf: CapabilityStatement
Title: "Example: Document Access Provider"
Usage: #example
Description: """
**Example** CapabilityStatement for a Document Access Provider.

Shows how a deployment declares actor conformance via `instantiates`. This
concrete deployment selects SMART Backend Services and therefore advertises
only `SMART-on-FHIR`.

See [Capability Discovery](capability-discovery.html) for guidance.
"""

* name = "ExampleDocumentAccessProvider"
* title = "Example: Document Access Provider"
* status = #draft
* experimental = true
* date = "2026-03-10"
* publisher = "Example Organization"
* kind = #instance
* implementation.description = "Example hospital document access provider"
* implementation.url = "https://example.org/fhir"
* fhirVersion = #4.0.1
* format[+] = #json
* format[+] = #xml

// Actor conformance — this server implements the EEHRxF Document Access Provider
* instantiates[+] = Canonical(document-access-provider-eu-api)

* rest[+].mode = #server
* rest[=].documentation = """
This server provides document exchange for European Patient Summaries and
Laboratory Reports. It supports MHD ITI-67 (Find Document References),
ITI-68 (Retrieve Document), and PDQm ITI-78 (Patient Demographics Query).
It implements the SMART FHIR Resource Server role for a pre-authorized
system-to-system deployment; its Authorization Server is a separate participant.
"""

* rest[=].security.service = http://terminology.hl7.org/CodeSystem/restful-security-service#SMART-on-FHIR
* rest[=].security.description = """
This deployment selects SMART Backend Services, validates access tokens, and enforces its granted
`system/DocumentReference.rs`, `system/Binary.r`, `system/Bundle.r`, and `system/Patient.rs` scopes.
Its SMART metadata advertises `client_credentials` and asymmetric client authentication. See
[Authorization](authorization.html#smart-app-launch).
"""

// ============================================================================
// DocumentReference — ITI-67 returns base FHIR DocumentReference resources
// ============================================================================
* rest[=].resource[+].type = #DocumentReference
* rest[=].resource[=].documentation = """
DocumentReference resources are served via ITI-67. The response uses base FHIR
DocumentReference resources without a required return profile.
"""

* rest[=].resource[=].interaction[+].code = #read
* rest[=].resource[=].interaction[+].code = #search-type

* insert DocumentReferenceProviderSearchParameters

// ============================================================================
// Binary — ITI-68 Retrieve Document
// ============================================================================
* rest[=].resource[+].type = #Binary
* rest[=].resource[=].documentation = "Document content retrieved via ITI-68."

* rest[=].resource[=].interaction[+].code = #read

// ============================================================================
// Patient — advertise EU Core Patient profile
// ============================================================================
* rest[=].resource[+].type = #Patient
* rest[=].resource[=].supportedProfile = "http://hl7.eu/fhir/base/StructureDefinition/patient-eu-core"
* rest[=].resource[=].documentation = "Patient lookup via PDQm ITI-78."

* rest[=].resource[=].interaction[+].code = #read
* rest[=].resource[=].interaction[+].code = #search-type

* rest[=].resource[=].searchParam[+].name = "identifier"
* rest[=].resource[=].searchParam[=].type = #token
* rest[=].resource[=].searchParam[+].name = "_id"
* rest[=].resource[=].searchParam[=].type = #token
