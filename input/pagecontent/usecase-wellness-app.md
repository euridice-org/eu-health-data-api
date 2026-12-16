### Overview

A wellness application is software, or a combination of hardware and software, intended for use by a natural person to process electronic health data for information on a person's health or for the delivery of care for purposes other than the provision of healthcare ([Art. 2(2)(ab)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_2_ab)).

Under EHDS, wellness application interoperability is not a separate API defined by this IG. A wellness application may claim interoperability with an EHR system only when the relevant common specifications and Annex II requirements are met ([Art. 47-48](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_47)). Article 48 limits sharing or transmission of data from the wellness application to the patient's Article 5 right to insert information into their EHR, with patient consent and control over the categories and circumstances of sharing.

Article 5 allows patients to insert information into their EHR through electronic health data access services or applications linked to those services. This page describes how those linked-application access and insertion use cases can use the same Interoperability Component transactions defined elsewhere in this IG.

### Scope



This page is informative about the exchange workflow. For interactive third-party app access,
see the recommendation in [Authorization](authorization.html#wellness-applications).
Patient identity, consent management, and eIDAS assurance remain deployment and Member State
responsibilities; an access token does not replace them.



### Participants

- **Wellness application** — [Document Consumer](actors.html#document-consumer) and/or [Resource Consumer](actors.html#resource-consumer); optionally [Document Publisher](actors.html#document-publisher) for patient-written data.
- **EHR system** — [Document Access Provider](actors.html#document-access-provider) and/or [Resource Access Provider](actors.html#resource-access-provider); may support the [Document Submission Option](actors.html#document-submission-option) for patient-written data
- **Health data access service** — Patient-facing access service that may authenticate the patient, establish consent, and link the wellness application; outside this IG's scope



For each protected API hop, the consuming application has the [Health Data API Authorization Client](ActorDefinition-eu-authorization-client-eu-api.html) role, the protected endpoint has the [Health Data API Resource Server](ActorDefinition-eu-authorization-resource-server-eu-api.html) role, and the [Health Data API Authorization Server](ActorDefinition-eu-authorization-server-eu-api.html) remains distinct. The selected SMART roles and flow depend on the hop described below.

For interactive access, the [Authentication Service](ActorDefinition-authentication-service-eu-api.html)
authenticates the user, potentially using a Wallet. It may be grouped with the Authorization Server
or separately deployed under an agreed trust relationship. Logging into the Wellness Application
does not authorize it to use an EHR API: the app must complete the selected API authorization flow,
which may reuse trusted authentication or request another sign-in. Neither an EHR-hosted login page
nor app-mediated identity-token exchange is required. The resulting API access token, not the Wallet
presentation or an OIDC ID token, accompanies the protected request. See the
[Wallet example](authorization.html#using-eidas-for-user-authentication) and
[optional groupings](actors.html#authentication-and-authorization-groupings).

Before an interactive request, identify the target FHIR base, register the app as described in
[Authorization](authorization.html#smart-app-launch), and use its [SMART discovery metadata](authorization.html#smart-discovery).
Select Patient or Clinician Access from the user's role and Standalone or EHR Launch from how the
app is started; the applicable [SMART App Launch](https://hl7.org/fhir/smart-app-launch/STU2.2/app-launch.html)
authorization-code and PKCE requirements are defined in
[Authorization](authorization.html#smart-app-launch). Note that future versions of this spec may be extended to cover dynamic app registration.



EHDS does not specify whether the wellness application sends data through the health data access service or directly to an EHR system after linkage and authorization have been established.

#### Wellness Application Exchange Patterns

- **HDAS-linked wellness exchange** — the patient identity, consent, and app-linking context is established through the health data access service or Member State access-service infrastructure. Classify the EHR-facing interaction separately: an interactive authorization uses Patient or Clinician Access; a server-side hop uses Backend Services only when all its applicability conditions hold.
- **Direct EHR wellness integration** — a wellness application exchanges EEHRxF data directly with an EHR system under an authorization model accepted by that deployment. This IG does not require EHR systems to implement health data access service app-linking or national patient-consent workflows locally.

#### Authorizing Patient Data Exchange



The [Wellness Applications section of Authorization](authorization.html#wellness-applications)
owns the authorization requirements. The following mappings identify the flow and participants
for each hop without adding separate conformance rules:

- **Wellness application to HDAS**: [SMART App Launch](https://hl7.org/fhir/smart-app-launch/STU2.2/app-launch.html). The wellness application is the [SMART App](ActorDefinition-smart-app-eu-api.html); the protected HDAS endpoint is a [SMART FHIR Resource Server](ActorDefinition-smart-fhir-resource-server-eu-api.html); and the [SMART Authorization Server](ActorDefinition-smart-authorization-server-eu-api.html) is distinct. The applicable Patient or Clinician Access capability set follows the user's role and the launch pattern.
- **Clinician-launched wellness application**: interactive SMART App Launch EHR Launch, with a [SMART Launching System](ActorDefinition-smart-launching-system-eu-api.html), SMART App, SMART Authorization Server, and protected SMART FHIR Resource Server. The applicable profile is Clinician Access for EHR Launch with current-patient context, or Clinician Access for Standalone when the app is not launched by an EHR.
- **Patient-launched wellness application**: interactive SMART App Launch with the EHR as FHIR server. The applicable profile is Patient Access for EHR Launch or Patient Access for Standalone Apps according to how the app is started. Write workflows follow the applicable Argonaut Write successor.
- **Preconfigured server-side access to a provider-hosted EHR**: [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/STU2.2/backend-services.html), with the client realized as a [SMART Backend Service](ActorDefinition-smart-backend-service-eu-api.html). This flow requires pre-authorized access, asymmetric confidential-client authentication, and no runtime end-user authorization; the protected endpoint is a SMART FHIR Resource Server and the SMART Authorization Server remains distinct.





These flows use the generic Health Data API Authorization Client, Health Data API Authorization Server,
and Health Data API Resource Server roles; the applicable SMART App or SMART Backend Service and SMART server roles
provide the protocol-specific conformance details.



### Accessing Patient Data

1. The patient authenticates to the health data access service or another Member State-recognized service context.
2. The patient authorizes a wellness application to access their data.
3. The wellness application acts as a Document Consumer and/or Resource Consumer.
4. The access endpoint acts as a Document Access Provider and/or Resource Access Provider. That endpoint may be the health data access service, national infrastructure, or another EHR-facing endpoint authorized under Member State rules.

### Art. 5: Insertion of Patient-Provided Data (Informative)

The [Patient-Provided Data](patient-provided-data.html) page illustrates how existing actors and transactions can support [EHDS Article 5](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_5). For example, the wellness application or its linked health data access service can act as a [Document Publisher](actors.html#document-publisher) using ITI-105, with a receiving system implementing the [Document Submission Option](actors.html#document-submission-option). A service holding patient-provided data can also expose it through existing document query/retrieval or resource query capabilities. These are informative examples, not a mandatory transport path.

See [Distinguishing Patient-Inserted Information](patient-provided-data.html#distinguishing-patient-provided-documents) for how patient- or representative-inserted information can be labeled, and [Regulatory Anchors — Article 5](regulatoryAnchors.html#article-5-insert) for the regulatory context.

Per [Art. 48(2)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_48), interoperability does not entail automatic sharing. The patient's consent and choice of data categories and circumstances, representative authority where relevant, and application linking are established through the applicable application, access-service, and Member State arrangements before exchange.

#### Future Work: Resource-Level Patient-Provided Data

Patient-provided data extends beyond priority-category documents. For individual resources (observations, medications, etc.), we recommend future work follows an approach analogous to the [FHIR CGM specification](https://build.fhir.org/ig/HL7/cgm/), modeling the needs of a specific use case and its interaction with care providers — for example:
- Continuous glucose monitoring and other device-sourced observations
- Patient-reported vitals/observations (fitness trackers, home monitoring)
- Patient-reported medications and supplements
