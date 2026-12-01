The CapabilityStatements of the [actors](actors.html) in this IG are its testable requirements. Each expectation on a resource, interaction, search parameter or security service can be checked by a test.

A conformance test suite for these actors is kept in a separate repository, [euridice-org/eu-health-data-api-test](https://github.com/euridice-org/eu-health-data-api-test), so tests can change without a change to this IG. It has one TestPlan per actor CapabilityStatement and runs on the EU Interoperability Test Bed (ITB). It supports the EHDS Digital Testing Environment ([Article 40](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=OJ:L_202500327#art_40)).

The test suite is informative. Where a test and this IG disagree, this IG governs: report test defects on the test repository, and specification defects against this IG. Passing the suite does not by itself show conformance to this IG.
