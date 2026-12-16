### EHDS Regulation

This Implementation Guide addresses technical requirements from the European Health Data Space (EHDS) regulation, specifically focusing on the interoperability requirements placed on EHR systems.

The regulatory basis is primarily found in EHDS ANNEX II - Essential Requirements for EHR Systems ([EUR-Lex](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II)), which describes an obligation for EHR systems to include an *Interoperability Component* that does the following:

- [EHDS Annex II §2.1](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II): "SHALL provide an **interface enabling access** to the personal electronic health data [formatted in EEHRxF]"
- [EHDS Annex II §2.2](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II): "SHALL **be able to receive** personal electronic health data [formatted in EEHRxF]"

Other EHDS articles mostly place obligations on Member States, healthcare providers, or access services. See [Other EHDS Articles](#other-ehds-articles), and [Article 5: Insert Information](#article-5-insert) for the patient insertion right.

Note that this IG does NOT create legal obligations on EHR Systems unless adopted by the European Commission.

### Xt-EHR Joint Action

This IG inherits and builds upon the work of the Xt-EHR Joint Action, which has created deliverables drafting the EHDS Implementing Acts. Two deliverables are central: D5.1 defines exchange requirements — how data flows between systems — and D8.1 defines the data model and conformance framework — what conformant data looks like. This IG implements D5.1 as FHIR actors and transactions for **exchange**, and references D8.1 **content** profiles carried by those exchanges.

These requirements have also been adjusted to harmonize with Xt-EHR Work Packages 6 and 7, which define requirements for each priority category.

For more details on the Xt-EHR work, see [the Xt-EHR Website](https://www.xt-ehr.eu/work-packages/). The Xt-EHR deliverables, including D5.1, D5.2, and D8.1, are available on the [Xt-EHR deliverables page](https://www.xt-ehr.eu/deliverables/).

### Requirements Framework

The EHDS regulation defines the Interoperability Component at a high level, but interoperability needs to be defined with technical precision in order for two systems to effectively achieve interoperability.

This table describes the bridge between the regulation text and precise and implementable specifications.

| **Layer**                     | **EHDS Regulation** | **EHR Functional Requirements** | **Technical Specifications (You Are Here)** |
|-------------------------------|---------------------|--------------------------------|---------------------------------------------|
| **Description**               | Law. High-level description of interoperability goals. | EHDS Implementing acts. System roles and capabilities, requirements on EHR systems to achieve those goals. | Strictly defined interoperability technical rules. Implementable guide describing use of FHIR (or other) specifications. **Basis of interoperability conformance.** |
| **Level of Technical Detail** | Low | Medium | High |
| **Example**                   | EHDS Annex II §2.1: The EHR system shall provide access to data in the EEHRxF format. | **api-access-doc**: The EHR system Interoperability Software Component SHALL offer an API that enables an external system to access and retrieve its priority category data modelled as FHIR Documents. | The **api-access-doc** requirement is met by implementing MHD ITI-67 and ITI-68 as Document Responder. Example: `GET [base]/DocumentReference?patient=123&type=...` |
| **Owner**                     | European Commission | European Commission (drafted by Xt-EHR), Member States | **To be decided** by the European Commission and Member States. SDOs (HL7 EU, IHE Europe) propose a draft with this Implementation Guide. |
{: .grid}


Legal authority flows from left to right on this diagram. Self-testing of an EHR system in the EHDS Digital Testing Environment is best enabled by the right-most technical specification layer; see [EHDS Article 40: Digital Testing Environment](#article-40-testing).

### Scope of This IG

The Xt-EHR Work Packages, notably WP 5.1, have drafted the middle layer: EHR Functional Requirements.

We inherit and evolve that work, focusing on the **technical specification layer** of these interoperability requirements, using off the shelf IHE and HL7 standards. The requirements themselves and how they are applied to EHR products are not defined in this IG. These are ultimately owned by the European Commission to be finalized in the EHDS Implementing Acts.

D5.1 defined **26 requirements** across three categories (see Xt-EHR D5.1 Annex for complete list):

- **[In Scope] 15 Interoperability Component requirements:** This implementation guide primarily focuses on the technical implementation of these requirements.
- **[Out of Scope] 6 Logging Component Requirements:** This Implementation Guide does not specify the logging component format or the interoperability of logs from EHR systems. EHDS ANNEX II requires the generation of local audit logs for review, but does not specify the data format or require interoperability of those logs. Implementers needing standardized audit logging should consider [IHE ATNA](https://profiles.ihe.net/ITI/TF/Volume1/ch-9.html) and [IHE BALP](https://profiles.ihe.net/ITI/BALP/index.html) (Basic Audit Log Patterns), which define FHIR AuditEvent-based audit log profiles. The IHE profiles used in this IG (MHD, PDQm, IUA) recommend but do not require ATNA grouping.
- **[Out of Scope] 5 General requirements:** D5.1 also defines general requirements covering software installation, documentation, performance, and safety of EHR systems. These are not testable API specifications and are therefore out of scope for this IG.

See [Logging and Audit Considerations (Informative)](logging-audit-considerations.html) for an explanation of API access events and later user access at a receiving system; this guidance does not add logging conformance requirements.

---
### Xt-EHR Deliverable 5.1

Xt-EHR Deliverable 5.1 interpreted 2.1 and 2.2 as two sides of a query-based architecture:

| Regulation | D5.1 Interpretation | IG Actor |
|------------|---------------------|----------|
| EHDS Annex II §2.1 "provide interface enabling access" | Producer: Serve queries for EEHRxF data | **Access Provider** |
| EHDS Annex II §2.2 "be able to receive" | Consumer: Initiate queries and receive responses | **Consumer** |

<div style="max-width: 70%; margin: 0 auto;">
{% include img.html img="5-1_exchange.png" caption="Query-Based Exchange Model" %}
</div>

This interpretation is grounded in the following rationale:

- **Clinical workflow fit**: When a patient arrives at a new care setting, their health data often resides elsewhere. Query-based exchange allows the treating provider to retrieve patient data *at the point of care*, rather than requiring precoordination with the data source to transmit the patient's data.
- **MyHealth@EU alignment**: EU Cross-border services are primarily modeled as query-based exchanges. The requesting country's National Contact Point queries the responding National Contact Point, which queries the providing country's systems.
- **Data availability**: Healthcare is 24/7. An API endpoint can serve requests at any time, ensuring data is accessible when needed for care. With a push architecture, data availability depends on the receiver being online and the sender initiating data transmission.

### EHDS Annex II §2.1: Provide Access {#annex-ii-21-provide-access}

The **Access Provider** actors ([Document Access Provider](actors.html#document-access-provider), [Resource Access Provider](actors.html#resource-access-provider)) satisfy [EHDS Annex II §2.1](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II) by serving Document and Resource FHIR queries.

#### Delegated Access Option

Alternatively, this IG proposes a path for EHR systems to delegate their [EHDS Annex II §2.1](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II) obligations to another system.

The EHR system implements the [Document Publisher](actors.html#document-publisher) role, publishing data to an Access Provider that serves queries on its behalf.

This pathway addresses real-world deployment scenarios:

- **Systems not suited for 24/7 API hosting**: Not every EHR system is well-suited to serving APIs. For example - an iPad clinician app may create clinical documents but cannot practically act as a server. Such systems "provide access" by publishing to an Access Provider.
- **Aggregation at hospital scale**: A hospital document management system (Access Provider) aggregates data from departmental modules (Publishers) to offer a unified access point for the healthcare organization. This provides a single "digital front door" and improved security benefits. 
- **Aggregation at national scale**: Healthcare organization EHRs (Publishers) submit documents to a national repository (Access Provider), which provides access across the region.

See [Actors](actors.html) for complete definitions and [Example Groupings](actors.html#example-groupings) for deployment illustrations.

---

### EHDS Annex II §2.2: Receive Data {#annex-ii-22-receive-data}

The **Consumer** actors ([Document Consumer](actors.html#document-consumer), [Resource Consumer](actors.html#resource-consumer)) satisfy [EHDS Annex II §2.2](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II) by initiating Document and Resource queries to retrieve and receive data from Access Providers.

#### Accepting Published Documents

Systems that need to accept documents pushed from Publishers (e.g., national infrastructure, regional repositories, integration engines) may implement the **[Document Submission Option](actors.html#document-submission-option)** on the Document Access Provider actor. This is an *additional* capability for systems acting as aggregation points—it is not required to satisfy [EHDS Annex II §2.2](https://eur-lex.europa.eu/eli/reg/2025/327/oj/eng#anx_II).

---

### EHDS Article 5: Insert Information {#article-5-insert}

[Article 5](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_5) gives natural persons, or their representatives referred to in [Article 4(2)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_4), the right to insert information in their own EHR. Inserted information must be clearly distinguishable as inserted by the person or representative, and natural persons must not be able to directly alter electronic health data inserted by health professionals.

The article says data is inserted "through electronic health data access services or applications linked to those services"; see [Health Data Access Service](usecase-health-data-portal.html) and [Wellness Application](usecase-wellness-app.html) pages. The regulation is unclear about which system "the EHR of those natural persons" refers to: a national or regional EHR, a healthcare provider's EHR, or another system. It also does not define information models for the inserted information. This IG's guidance assumes priority category documents, such as those the person downloaded under [Article 3(2)](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_3), and leaves models for patient-authored content out of scope. Member States are responsible for deciding how the right is met, including how the person and any representative are authenticated and authorized.

This IG provides informative guidance on how existing actors and transactions can support this use case: [Patient-Provided Data (Article 5)](patient-provided-data.html).

---

### EHDS Article 40: Digital Testing Environment {#article-40-testing}

[Article 40](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_40) requires the Commission and Member States to provide digital testing environments for assessing the harmonised software components of EHR systems. Manufacturers use them before placing an EHR system on the market.

This IG supports testing of the exchange requirements it models: an EHR system can prove that it responds to the queries it claims to support. For example, a digital testing environment can check that a Document Access Provider returns a patient's Patient Summary for an ITI-67 query, and returns the document itself with ITI-68. The actor CapabilityStatements state what each system claims; see [Testing](testing.html) for how those claims become test scenarios.

---

### Other EHDS Articles {#other-ehds-articles}

Annex II is the primary source of requirements on EHR systems. Most other EHDS articles oblige Member States, healthcare providers, or access services; EHR systems support those obligations through the interfaces in this IG. [Annex II §1.3](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#anx_II) links the two: an EHR system's interoperability features "uphold the rights of natural persons, in line with the intended purpose of the EHR system, as set out in Chapter II."

| Article | Text | Applies to | In this IG |
| --- | --- | --- | --- |
| [Art. 3](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_3) Access | "… the right to access … through the electronic health data access services referred to in Article 4." | Natural persons, via access services | [Health Data Access Service](usecase-health-data-portal.html) |
| [Art. 4](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_4) Health data access services | "Member States shall ensure that one or more electronic health data access services … are established …" | Member States | [Health Data Access Service](usecase-health-data-portal.html), [Implementation](implementation.html) |
| [Art. 5](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_5) Insert information | "… the right to insert information in the EHR of those natural persons through electronic health data access services or applications linked to those services …" | Natural persons, via access services | [Article 5](#article-5-insert) above; [Patient-Provided Data](patient-provided-data.html) |
| [Art. 6](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_6) Rectification | "Electronic health data access services … shall enable natural persons to easily request online the rectification …" | Access services | Not addressed |
| [Art. 7](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_7) Portability | "… to request a healthcare provider to transmit … to another healthcare provider of their choice …" | Healthcare providers | [Document Exchange](document-exchange.html), [Resource Access](resource-access.html) |
| [Art. 8](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_8) Restrict access | "… the right to restrict the access of health professionals and healthcare providers …" | Natural persons; Member States | Not addressed |
| [Art. 9](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_9) Information on access | "… the right to obtain information … on any access … through the health professional access service …" | Natural persons, via the HPAS | Not addressed |
| [Art. 10](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_10) Opt-out | "Member States' laws may provide that natural persons have the right to opt out …" | Member States | Not addressed |
| [Art. 12](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_12) Health professional access services | "Member States shall ensure that health professionals are able to access … through health professional access services." | Member States | [Health Professional Access Service](usecase-health-professional-portal.html) |
| [Art. 13](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_13) Registration | "… healthcare providers register the relevant personal electronic health data … in an electronic format in an EHR system." | Member States, healthcare providers | EHR data entry; supports the API components defined here |
| [Art. 14](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_14) Priority categories | Defines the priority categories; application dates per category are in Art. 105. | — | [Priority Categories](priority-categories.html) |
| [Art. 23](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_23) MyHealth@EU | "Member States shall ensure the connection of all healthcare providers to their national contact points …" | Commission, Member States | [Cross-Border (NCP)](usecase-cross-border-ncp.html) |
| [Art. 25](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_25) Harmonised components | "EHR systems shall include a European interoperability software component … and a European logging software component …" | EHR systems | Interoperability component: this IG. Logging component: not yet addressed. |
| [Art. 48](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_48) Wellness applications | "Manufacturers of wellness applications may claim interoperability with an EHR system, provided that the relevant common specifications and essential requirements … are met." | Wellness app manufacturers | [Wellness Application](usecase-wellness-app.html) |
{: .grid}

---

### Requirements Table

The following table maps each D5.1 interoperability requirement to its implementation in this IG:

#### API Requirements (Access Provider)

> **Terminology note:** D5.1 uses "Producer" to describe the system serving the query API. This IG uses "Access Provider" to make the API-serving role explicit and avoid confusion with content creation.

| D5.1 Req ID | D5.1 Normative Requirement | EHDS Basis | Actor | IG Section | Technical Spec |
|-------------|----------------------------|------------|-------|------------|----------------|
| `api-provider-general` | The EHR system acting as a provider SHALL provide access to its priority category data by offering an API that complies to the EHDS API specification. | Annex II §2.1 | Access Provider | [Document Access Provider](actors.html#document-access-provider), [Resource Access Provider](actors.html#resource-access-provider) | This IG |
| `api-provider-backendAuthDiscovery` | The EHR system Interoperability Software Component SHALL enable discovery of its authorization server information to enable a consumer to retrieve authorization. | Annex II §1.4, Art. 36(3)(e) | Access Provider | [Authorization - Discovery](authorization.html#authorization-server-discovery) | SMART .well-known/smart-configuration, IHE IUA |
| `api-provider-backendAuthProvideToken` | The EHR system Interoperability Software Component SHALL support issuing authorization tokens to consumer EHR systems. | Annex II §1.4, Art. 36(3)(e) | Access Provider [1] | [Get Access Token (ITI-71)](authorization.html#get-access-token) | SMART Backend Services token endpoint, IHE IUA |
| `api-provider-backendAuthRequireToken` | The EHR system Interoperability Software Component SHALL require a valid authorization token from the Consumer EHR on Interoperability Component exchange. | Annex II §1.4, Art. 36(3)(e) | Access Provider | [Incorporate Access Token (ITI-72)](authorization.html#incorporate-access-token) | Bearer token validation, IHE IUA |
| `api-provider-patient` | The EHR system Interoperability Software Component SHOULD offer a patient lookup API. | Annex II §2.1 | Access Provider | [Patient Demographics Supplier](patient-match.html) | PDQm ITI-78 |
| `api-provider-doc` | The EHR system Interoperability Software Component SHALL offer an API that enables an external system to access and retrieve its priority category data modelled as FHIR Documents. | Annex II §2.1 | Access Provider | [Document Responder](document-exchange.html) | MHD ITI-67, ITI-68 |
| `api-provider-resource` | The EHR system Interoperability Software Component SHALL offer search and read access via individual FHIR Resource API(s). | Annex II §2.1 | Access Provider | [Clinical Data Source](resource-access.html) | IPA Server |

[1] **Note on Authorization Server:** The EHR system may or may not be bundled with its own authorization server. See [Authorization Server Deployment](authorization.html#authorization-server-deployment) for details.


#### API Requirements (Consumer)

| D5.1 Req ID | D5.1 Normative Requirement | EHDS Basis | Actor | IG Section | Technical Spec |
|-------------|----------------------------|------------|-------|------------|----------------|
| `api-consumer-general` | The EHR system Interoperability Software Component acting as a consumer SHALL consume external priority category data via an API conforming to the EHDS API specification. | Annex II §2.2 | Consumer | [Document Consumer](actors.html#document-consumer), [Resource Consumer](actors.html#resource-consumer) | This IG |
| `api-consumer-backendAuthObtainToken` | The EHR system Interoperability Software Component SHALL obtain an authorization token from the provider's designated authorization server. | Annex II §1.4, Art. 36(3)(e) | Consumer | [Get Access Token (ITI-71)](authorization.html#get-access-token) | SMART Backend Services client credentials grant, IHE IUA |
| `api-consumer-backendAuthPresentToken` | The EHR system Interoperability Software Component SHALL present a valid token to the Provider EHR on Interoperability Component Exchange. | Annex II §1.4, Art. 36(3)(e) | Consumer | [Incorporate Access Token (ITI-72)](authorization.html#incorporate-access-token) | Bearer token in Authorization header |
| `api-consumer-patient` | The EHR system Interoperability Software Component SHALL support an external patient lookup query API. | Annex II §2.2 | Consumer | [Patient Demographics Consumer](patient-match.html) | PDQm Consumer |
| `api-consumer-doc` | The EHR system Interoperability Software Component SHALL support an external document query API. | Annex II §2.2 | Consumer | [Document Consumer](document-exchange.html) | MHD Document Consumer |
| `api-consumer-resource` | The EHR system Interoperability Software Component SHALL support an external resource query API. | Annex II §2.2 | Consumer | [Clinical Data Consumer](resource-access.html) | IPA Client |

### Content Format Requirements

These requirements apply regardless of which pathway is used to provide or receive data. The content must be valid EEHRxF whether served directly by an Access Provider or published via ITI-105.

| D5.1 Req ID | D5.1 Normative Requirement | EHDS Basis | Actor | IG Section | Technical Spec |
|-------------|----------------------------|------------|-------|------------|----------------|
| `api-producer-data` | The EHR system SHALL be capable of providing priority category data that conforms to the EEHRxF data format. | Annex II §2.1, §2.4 | Any system providing data | Priority Category Content Profiles | HL7 EU Content IGs |
| `api-consumer-data` | The EHR system SHALL be able to receive and handle data conforming to the EEHRxF data format. | Annex II §2.2 | Any system receiving data | Priority Category Content Profiles | HL7 EU Content IGs |

### Security Requirements

| D5.1 Req ID | D5.1 Normative Requirement | EHDS Basis | Actor | IG Section | Technical Spec |
|-------------|----------------------------|------------|-------|------------|----------------|
| `api-backendEncryption` | The EHR system Interoperability Component SHALL be capable of transport-encrypted data exchange. | Annex II §1.4, Art. 36(3)(e) | All | [Transport Security](authorization.html#transport-security) | TLS 1.2+ |

---

### Xt-EHR Deliverable 8.1: Data Model and Conformance Framework

The preceding sections describe how this IG implements D5.1's exchange requirements. This section describes the relationship to D8.1, which defines the data model and conformance framework for the content that flows through those exchanges.

D8.1 defines what conformant health data looks like: the fields a Patient Summary must contain, the obligations on systems that create or consume that data, and the scope of conformance a system can claim. This IG implements D5.1's exchange requirements as FHIR actors and transactions. The Content IGs implement D8.1's data requirements as FHIR profiles. Together, they provide a complete interoperability specification.

> Note: [D8.1](https://www.xt-ehr.eu/deliverables/) is published on the Xt-EHR deliverables page. This section summarizes the concepts this IG builds upon.

<div style="max-width: 70%; margin: 0 auto;">
{% include img.html img="ContentExchangeXtEhr.png" caption="Relationship between Xt-EHR deliverables and this IG. D5.1 exchange requirements are implemented by MHD (document exchange) and IPA (resource exchange). D8.1 data content profiles are implemented by HL7 EU Priority Category IGs and HL7 EU Core Resources." %}
</div>

#### D8.1 Conformance Paths

D8.1 defines two types of Interoperability Profile that a system can claim conformance to:

**Priority Interoperability Profiles** apply to systems that produce or consume a complete priority dataset — a Patient Summary, a Discharge Report, a Laboratory Report, an Imaging Report, an ePrescription, or an eDispensation. Patient Summary, Discharge Report, Laboratory Report, and Imaging Report are structured as FHIR Documents.

**Resource Interoperability Profiles** apply to systems that support individual clinical resources — allergies, conditions, immunizations, medications, observations, and others — without producing or consuming complete priority datasets. D8.1 calls this *scoped conformance*: a system is assessed only for the resources it claims to support.

These are separate conformance paths. A vaccination registry that serves Immunization resources claims conformance to the Immunization Resource Interoperability Profile. A hospital EHR that produces full Patient Summaries claims conformance to the Patient Summary Priority Interoperability Profile. Both are valid under D8.1.

#### Content vs Exchange

D8.1 defines **content**: data structure and obligations. D8.1's Producer and Consumer roles describe content creation and consumption — a Producer populates conformant data; a Consumer processes received data. The Content IGs fulfill these obligations as FHIR profiles.

D5.1 defines **exchange**: how conformant data moves between systems via APIs. This IG implements D5.1 as FHIR actors and transactions (see [Xt-EHR Deliverable 5.1](#xt-ehr-deliverable-51) above).

Neither deliverable states which exchange pattern serves which content profile type. This IG bridges that gap: [Priority Categories](priority-categories.html) maps each priority category to its content specification and exchange pattern. A conformant implementation combines both — for example, the [Retrieve a Patient Summary](example-patient-summary.html) use case requires the EU Patient Summary IG for content and this IG's document exchange for transport.

For medication data, this IG covers reading MedicationRequest and MedicationStatement as individual resources via resource exchange. The ePrescription and eDispensation workflow transactions (prescribing, dispensing) are out of scope and handled by [IHE MPD](https://profiles.ihe.net/PHARM/MPD/index.html).

#### D8.1 Profile Dependencies

D8.1 specifies that when a Priority Interoperability Profile references another profile (e.g., a Patient Summary references the EHDS Patient profile), the referenced profile's data obligations also apply. This is a data model requirement: the Patient resource inside a Patient Summary must conform to the EHDS Patient profile. It does not by itself mandate independent resource-level exchange for that resource. Data model conformance is the Content IGs' domain; exchange is this IG's domain, based on the system's declared conformance path.

---
