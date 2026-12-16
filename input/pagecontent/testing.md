This page describes how EHR systems can test the exchange requirements in this IG. Testing that content conforms to the EHDS data models is covered by the content IGs and the FHIR validator, and is out of scope here.

Exchange testing lets a system prove that it meets the EHDS requirement to provide access, by showing that it responds to the queries this IG models. For example, a test can check that a [Document Access Provider](actors.html#document-access-provider) returns a patient's Patient Summary for an ITI-67 query, and returns the document itself with ITI-68.

The requirements tested go from high to low:

1. [Regulatory Anchors](regulatoryAnchors.html) shows the EHDS requirements for EHR systems, and which actor implements each.
2. [Actors](actors.html) shows how an EHR system claims the capabilities that meet those requirements.
3. Each actor's CapabilityStatement lists those capabilities: the resources, interactions, search parameters and security services it supports.
4. A test plan turns each CapabilityStatement into test scenarios that a digital testing environment runs against the EHR system.

### Test Suite

A test suite for these actors is kept in a separate repository, [euridice-org/eu-health-data-api-test](https://github.com/euridice-org/eu-health-data-api-test), so tests can be fixed and extended faster than this specification changes.

- Each actor CapabilityStatement has one test plan.
- Each test is a Gherkin scenario, tagged with the requirement it covers.
- Test data and expected results are defined as fixtures.
- The scenarios run on the EU Interoperability Test Bed (ITB) against the system under test, which produces a test report.

For example, the [Document Access Provider](CapabilityStatement-document-access-provider-eu-api.html) CapabilityStatement lists searching DocumentReference by `patient` and `type`. Test `dap-007` in the Document Access Provider test plan is tagged with that requirement (`@covers:DocumentReference.search-type`). It searches `DocumentReference?type=http://loinc.org|60591-5&patient=[id]` and checks that the server returns a search result in which every DocumentReference is a Patient Summary. See also the [Grouped Document Publisher/Access Provider Test Plan](https://euridice-org.github.io/eu-health-data-api-test/en/TestPlan-eu-api-document-publisher-access-provider-tests.html).

Each test should be backed by a requirement in this IG which is traceable to the regulation. When a test fails, check that requirement. If the test assumes something this IG doesn't require, report it on the test repository. If the requirement itself is wrong or unclear, report it against this IG.
