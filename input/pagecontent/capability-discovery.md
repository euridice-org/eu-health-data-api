### Overview

Systems discover capabilities via FHIR CapabilityStatement (`GET /metadata`). Consumers inspect a provider's functionality before attempting transactions.

### Transaction

Capability discovery uses the standard FHIR [capabilities interaction](https://hl7.org/fhir/R4/http.html#capabilities):

```
GET [base]/metadata
```

In this IG, the CapabilityStatement declares:
- Actor conformance, in `instantiates` (see [Actor Conformance](#actor-conformance-via-instantiates))
- Authorization, in the security service coding (see [Authorization Discovery](#authorization-discovery))
- Supported resources, interactions, search parameters and profiles, in `rest.resource` and `supportedProfile`, as in core FHIR

Which content IGs or priority categories a system supports is agreed out of band; it is not declared in the CapabilityStatement. For resource access, the CapabilityStatement follows [IPA](https://hl7.org/fhir/uv/ipa/): resource types, interactions and search parameters.

### Authorization Discovery



FHIR capability discovery at `[base]/metadata` declares the API interactions and security
service coding. It is not OAuth endpoint metadata. Where SMART is selected by
[Authorization](authorization.html#environment-specific-requirements), the client discovers
the authorization configuration from `[base]/.well-known/smart-configuration`, which publishes
absolute endpoints, supported grants, capabilities, client-authentication methods, signing
algorithms, and scopes. Interactive SMART modes additionally publish the authorization endpoint,
PKCE and launch capabilities; Backend Services publishes `client_credentials`, asymmetric
authentication, and applicable `system/` scopes.

The discovered Authorization Server need not be co-located with the FHIR server. Its
[Authentication Service](ActorDefinition-authentication-service-eu-api.html) may be grouped with it
or separately deployed; this does not create an additional SMART discovery endpoint or FHIR
security-service code. See [authentication and API authorization](authorization.html#authentication-and-api-authorization).

Where IUA is selected, the established deployment preconfigures the Authorization Server and
the client applies the selected IUA metadata and transaction requirements. A CapabilityStatement
does not replace either SMART or IUA metadata. See [SMART conformance](https://hl7.org/fhir/smart-app-launch/STU2.2/conformance.html)
and [IHE IUA ITI-103](https://profiles.ihe.net/ITI/TF/Volume2/ITI-103.html).



### Provider Actors

Different provider actors advertise different capabilities:

- **Document Access Provider**: Advertises document exchange capabilities (MHD ITI-67, ITI-68 transactions; ITI-105 with Document Submission Option)
- **Resource Access Provider**: Advertises resource query capabilities (IPA patterns)

A system may implement one or both.

### Actor Conformance via `instantiates`

Servers SHALL list the CapabilityStatements in this IG that they conform to in `CapabilityStatement.instantiates`:

- [Document Access Provider](CapabilityStatement-document-access-provider-eu-api.html)
- [Document Access Provider — Document Submission Option](CapabilityStatement-document-access-provider-submission-option-eu-api.html)
- [Grouped Document Publisher/Access Provider](CapabilityStatement-document-publisher-access-provider-eu-api.html)
- [Resource Access Provider](CapabilityStatement-resource-access-provider-eu-api.html)

Consumers inspect `instantiates` to determine which actor roles and exchange patterns a server supports.

These CapabilityStatements describe the actors this IG defines, not content models: support for content IGs is agreed out of band, so a server does not need a CapabilityStatement per content IG. A server can also list other CapabilityStatements it conforms to, such as the [IPA Server](https://hl7.org/fhir/uv/ipa/CapabilityStatement-ipa-server.html).

### Profile Declarations

The normative CapabilityStatements in this IG declare `supportedProfile` for Patient using the [EU Core Patient](http://hl7.eu/fhir/base/StructureDefinition/patient-eu-core) profile.

ITI-67 search results use base FHIR DocumentReference resources. This guide defines no DocumentReference return profile, so those CapabilityStatements declare none through `supportedProfile`.

### Example Capability Discovery Flow

```mermaid
sequenceDiagram
    participant Consumer
    participant Provider

    Consumer ->> Provider: GET [base]/metadata
    Provider -->> Consumer: CapabilityStatement

    Note over Consumer: Consumer inspects:<br/>- instantiates (actor conformance)<br/>- rest.security (authorization)<br/>- rest.resource (resources, interactions,<br/>search parameters, profiles)
```

  {% include figure-caption.html caption="Capability discovery flow" %}

### Example: Document Access Provider

See the [example CapabilityStatement](CapabilityStatement-example-capabilitystatement-document-access-provider.html) for a Document Access Provider.

The key elements a consumer looks for:

```json
{
  "instantiates": [
    "...CapabilityStatement/document-access-provider-eu-api"
  ],
  "rest": [{
    "resource": [{
      "type": "DocumentReference"
    }, {
      "type": "Patient",
      "supportedProfile": [
        "...patient-eu-core"
      ]
    }]
  }]
}
```

### See Also
- [FHIR CapabilityStatement](https://hl7.org/fhir/R4/capabilitystatement.html)
- [Actors and Transactions](actors.html)
- [IHE MHD](https://profiles.ihe.net/ITI/MHD/)
- [Document Exchange](document-exchange.html)
