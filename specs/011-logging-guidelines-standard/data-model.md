# Documentation Content Model: Logging Guidelines Standard

This feature has no runtime data model. The following content concepts organize the standard and its requirement coverage.

| Content concept | Guidance it contains | Related requirements |
|---|---|---|
| Event record | Significant-event fields, stable event names, field semantics and exporter/native-field equivalence | FR-003, FR-004 |
| Severity and exception report | Severity by operational impact, safe error type/code, useful context and deliberate single-layer reporting | FR-005, FR-008 |
| Correlation context | Trace/span propagation and useful request, job, message or workflow identifiers | FR-006 |
| Search dimensions | Bounded indexed labels and avoidance of unbounded high-cardinality values | FR-007 |
| Data protection | Prohibited content, allowlisting, approved references/redaction and leak checks | FR-009 |
| Audit event and delivery policy | Logical separation from diagnostics, applicable fields, policy-controlled access/integrity/retention and delivery failure handling | FR-010 |
| Production diagnostic policy | Applicable levels, sinks, collection, access, redaction, retention, sampling and sink failure behavior | FR-011 |
| CLI output boundary | Separate designated diagnostic output from documented machine-readable output and exit behavior | FR-012 |
| Spec Kit verification guidance | Spec/contract capture, plan decisions and proportionate tasks/evidence | FR-013, FR-014 |

The index and skill are navigation entries that point to the standard. They do not own or duplicate its policy.
