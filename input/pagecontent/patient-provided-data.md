### Overview

<div class="stu-note" markdown="1">
This page describes an initial approach for supporting patient insertion of data. Patient insertion use cases are expected to develop further with the EHDS implementing acts and Member State implementations. This guidance, including the labeling approach, may change based on implementer feedback.
</div>

[Article 5](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_5) of the EHDS Regulation gives natural persons, or their representatives referred to in [Article 4(2)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_4), the right to insert information in their own EHR through electronic health data access services or applications linked to those services. This page provides **informative guidance** on how existing actors and transactions defined in this IG can support this right. Patient-provided data is not restricted to a single transport method, such as [Document Publication](document-exchange.html#document-publication); it can use any transaction in this IG, such as [Document Consumption](document-exchange.html#document-consumption).

Article 5 places the means of insertion with the [Health Data Access Service](usecase-health-data-portal.html) (HDAS) and applications linked to it, which Member States provide under [Article 4(1)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_4). Whether inserted information must then reach a particular EHR system depends on how the Implementing Acts or each Member State interprets "the EHR of those natural persons". This IG adds no net new Article 5 requirements on EHR systems, but describes how EHR systems can support this right through the Interoperability Component and existing transactions described in this guide.

The regulation attaches two conditions:

1. **Distinguishability** — inserted information "shall be clearly distinguishable as having been inserted by the natural person or by his or her representative". This lets a receiving system or user tell inserted information apart from information recorded by health professionals.
2. **Non-alteration** — natural persons and their representatives "shall not be able to directly alter the electronic health data and related information inserted by health professionals". Because this requirement applies to how natural persons interact with data, it is not implemented here.

It is important to differentiate several related concepts:

- **Patient Insertion of Data:** the fact that a patient or representative decided to share their information into their record. This is the focus of this page; see [Distinguishing Patient-Inserted Information](#distinguishing-patient-provided-documents).
- **Authorship of data:** who wrote the content. This could be provider-created data, recorded in the content (for example `Composition.author`), or patient-created data; see [Patient-Authored Content](#patient-authored-content).
- **Submitting system:** the system that performed the transaction, for example a [wellness application](usecase-wellness-app.html) facilitating patient insertion of data. This can be derived from the authorization context and audit.

Consider two use cases:

- **Patient Transport of Provider-Created Data:** for example, a priority category document the person downloaded through a health data access service under [Article 3(2)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_3) and inserted elsewhere. The original author remains the author, but the patient has made the decision to insert the data.
- **Patient-Authored Data:** content the person wrote or collected themselves; see [Patient-Authored Content](#patient-authored-content).

See [Regulatory Anchors — EHDS Article 5](regulatoryAnchors.html#article-5-insert) for more details about the regulatory source.

### Scope

This page does not define net new clinical data models for patient-authored content.

Patient authentication, application linking, consent capture, verification of representative authority, and clinical review workflows are deployment or Member State concerns. They are described here only to explain how they relate to API exchange.


### Distinguishing Patient-Inserted Information {#distinguishing-patient-provided-documents}

Inserted information can be marked with a security label and, where more detail is needed, Provenance.

#### Security Label

For priority category documents, inserted information SHOULD be labeled with these [v3 ObservationValue](http://terminology.hl7.org/CodeSystem/v3-ObservationValue) security labels:

- `PATRPT` (patient reported): inserted by the natural person.
- `SDMRPT` (substitute decision maker reported): inserted by their representative.

This IG does not constrain where the label is placed; that is left to the needs of the implementation, for example `DocumentReference.securityLabel`, `Bundle.meta.security` of the FHIR document, or both.[^ai]

#### Provenance

[Provenance](https://hl7.org/fhir/R4/provenance.html) is not required. Implementations that need more detail than the label can use it, for example `Provenance.entity` pointing to the original document, or `Provenance.agent` recording the application that inserted the information on the person's behalf.

### Patient-Authored Content {#patient-authored-content}

This IG focuses on labeling the patient insertion of data; it does not model authorship of patient data. That is left to content models. Where an existing content model supports patient-authored content, such as the [patient story section](https://build.fhir.org/ig/HL7/fhir-ips/en/StructureDefinition-Composition-uv-ips-definitions.html#Composition.section:sectionPatientStory) of the IPS, it can be exchanged and labeled as described on this page.

New content models for patient-created data, such as vitals, fitness tracker data or continuous glucose monitoring from wellness applications, are out of scope. See [Future Work: Resource-Level Patient-Provided Data](usecase-wellness-app.html#future-work-resource-level-patient-provided-data).

### Security Model (Informative) {#security-model}

The following describes responsibilities in an example deployment. The existing [Authorization](authorization.html) requirements apply to system-to-system transactions.

1. **Person authentication and representative authority.** The access service authenticates the person and verifies any representative authority using the applicable Member State arrangements.
2. **Application linking and consent.** The service establishes which application can act for the person and which data may be shared, under the applicable consent arrangements.
3. **System-to-system trust.** In the publish example, the submitting service obtains a token through SMART Backend Services / IHE IUA and presents it on the ITI-105 request. Existing scopes, such as `system/DocumentReference.c`, govern transaction access. The receiving service relies on a trust arrangement with the submitting service for person authentication, representative authority, and consent.
4. **Labeling.** Patient- or representative-inserted information can be labeled as described in [Distinguishing Patient-Inserted Information](#distinguishing-patient-provided-documents).
5. **Audit.** Implementers can use existing audit mechanisms. Audit log formats are outside this IG's scope; see [Regulatory Anchors](regulatoryAnchors.html).

### Example Exchange Paths {#example-exchange-paths}

A patient-facing [Health Data Access Service](usecase-health-data-portal.html) or [linked application](usecase-wellness-app.html) could use existing actors as follows:

1. **Publish a document.** The service establishes the person's identity, authority, and consent, obtains system-to-system authorization, and identifies the patient, for example using the existing [patient lookup](patient-match.html) mechanisms. Acting as a [Document Publisher](actors.html#document-publisher), it submits an EEHRxF document through [ITI-105 Simplified Publish](document-exchange.html#iti-105-simplified-publish) to a Document Access Provider implementing the [Document Submission Option](actors.html#document-submission-option).
2. **Expose documents for query and retrieval.** The service holding patient-provided documents can act as a [Document Access Provider](actors.html#document-access-provider). An authorized Document Consumer finds and retrieves them through ITI-67 and ITI-68. How the person initially supplies the data to that service is outside this exchange.
3. **Expose existing resource data for query.** Where suitable content models exist, a service can make patient-provided data available through the existing [Resource Access Provider](actors.html#resource-access-provider) query/read capabilities. This does not define an API for patients to create or update individual resources.

ITI-105 is one concrete submission example, not a mandatory route for all patient-provided information. The need to distinguish patient-inserted data applies across exchange paths.

### Examples

These informative examples show a patient-inserted, practitioner-authored document submitted with [ITI-105](document-exchange.html#iti-105-simplified-publish) and then returned to a Document Consumer by an [ITI-67](document-exchange.html#document-consumption) query. The original author remains the author; the `PATRPT` label marks the patient insertion.

- [Patient-Inserted Document](Bundle-example-patient-inserted-document.html) — a practitioner-authored FHIR document labeled `PATRPT` in `Bundle.meta.security`
- [ITI-105 Simplified Publish Request](DocumentReference-example-patient-inserted-iti105.html) — the DocumentReference submitted by the health data access service, with the document embedded and `securityLabel` mirroring `PATRPT`
- [ITI-67 Query Result](Bundle-example-patient-inserted-searchset.html) — a search result containing the patient-inserted document alongside a clinician-published one

[^ai]: The approach is similar to marking AI-generated content: the [AI Transparency on FHIR](https://build.fhir.org/ig/HL7/aitransparency-ig/) IG also uses a `meta.security` label for the common case, with Provenance for detail.
