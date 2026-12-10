Status: Superseded

# 0001: Write the WC-1 Flow's XML without a retrieved sample or the Metadata API guide

- History: superseded on 2026-12-08 (was Approved). See "Superseded" at the end.
- Date: 2026-12-08
- Story: WC-1
- Departs from: `docs/standards/flow.md` ("Never guess XML elements or enum values; compare with a retrieved Flow or the Metadata API reference") and `docs/standards/metadata.md` ("Never guess element names … check a retrieved sample or the Metadata API Developer Guide").
- Constitution: no exception. Principles 9, 10 and 12 are met by the checks below.

## Context

WC-1 needs the record-triggered after-save Flow `Warranty_AfterSave_Validate` (spec 1.1, plan 3.1). The standards require its XML to be checked against a retrieved Flow or the Metadata API reference. On 2026-12-08 neither was available:

- The `asoc` org has no record-triggered Flow to retrieve. Every Flow but one belongs to a Salesforce-managed package; the exception is a Draft transaction-security Flow with no record trigger and no Custom Error element.
- The Metadata API Developer Guide could not be read from the development machine: the web page returned 403, the Help article rendered empty, and the PDF failed certificate verification.

Other routes were considered. Building the Flow in Flow Builder and retrieving it is an org change that needs separate authorisation. Waiting for access to the guide delays the story with no date.

## Decision

Write the Flow's XML from the team's knowledge of Flow metadata, starting from a generic after-save template that follows flow.md: transition-based entry formula, one Get Records outside any loop, a Decision on an empty result, a Custom Error, no writes, Draft status, and descriptions on the Flow and every element.

The following points are unverified and are checked as listed:

| Unverified point                                                                 | Checked by                                                                                  |
| -------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| Element names and order for Custom Error (`customErrors`, `customErrorMessages`) | Deployment validation (plan step 3) accepts the file; then the deploy result lists the Flow |
| Whether the start element needs a filter-logic setting with the entry formula    | Deployment validation                                                                       |
| `ISNEW()` and `ISCHANGED()` allowed in the entry formula at API 68.0             | Deployment validation, then the debug run (plan step 6)                                     |
| Custom Error stops an after-save save                                            | Debug run, then the overlap tests after activation (plan steps 6 to 8)                      |
| Run context: system context, with `runInMode` left out                           | Manual check for criterion 12 (plan 5.1)                                                    |
| The status code Apex sees when the Custom Error fires                            | First run of `WarrantyOverlapTest`; tests assert the message until the code is observed     |

## Consequences

- If validation rejects the XML, the error is reported and the file is corrected. A failed validation or deploy is never retried automatically.
- If the debug run or the tests show that Custom Error does not stop an after-save save, build stops. That would need a design change, not a build fix.
- Once the Flow is deployed, a retrieve of it from the org becomes the reference sample for later stories (WC-2 to WC-8). They follow flow.md as written, so this record does not extend to them.
- This record covers only `Warranty_AfterSave_Validate`. Other WC-1 metadata types without a full sample are not covered by it.

## Approval

Needs approval by the project owner before the Flow is built. Not an exception to the constitution, so tech-lead approval is not required.

- Approved by: project owner (Abhishek-Saxena-Online-Content)
- Date: 2026-12-08

## Superseded

- Date: 2026-12-08, on the project owner's instruction. Nothing was built under this record.
- Reason: the Metadata API Developer Guide for 68.0 is now available on the development machine (`reference/api_meta.txt`, see CLAUDE.md). `flow.md` and `metadata.md` allow a check against the Metadata API reference when no retrieved sample exists, so the Flow no longer departs from either standard.

The Flow `Warranty_AfterSave_Validate`, and the after-save template it is to be written from, were checked against the guide's Flow type (printed pages 1283 to 1389) on 2026-12-08:

- Confirmed: `customErrors` holds `customErrorMessages`, each with `errorMessage` and `isFieldError` (both required; `false` shows the message on the record). Custom Error is described as rolling back the change that triggered the Flow. `processType` `AutoLaunchedFlow`, `triggerType` `RecordAfterSave`, `status` `Draft`, `filterFormula` (record-triggered Flows, API 55.0 and later). `getFirstRecordOnly` needs `storeOutputAutomatically` true, which needs `processType` `Flow` or `AutoLaunchedFlow`. The filter operators `EqualTo`, `NotEqualTo`, `LessThanOrEqualTo`, `GreaterThanOrEqualTo` and the condition operator `IsNull` exist. `locationX`, `locationY` and a rule's `label` are required.
- Contradicted or unclear in the guide: `connector` is marked required on a Custom Error, which the plan places last. `recordTriggerType` is said to apply only to `RecordBeforeSave` and `DataCloudDataChange`. `assignNullValuesIfNoRecordsFound` is supported only when `storeOutputAutomatically` is false, although the guide's own sample sets both. `runInMode` carries no restriction by Flow type, and the guide does not say how a record-triggered Flow runs without it.
- Not covered by the guide: `ISNEW()` and `ISCHANGED()` in an entry formula, whether `filterLogic` is needed with `filterFormula`, whether Custom Error stops an after-save save at run time, and the status code Apex sees.

These open points move to the WC-1 plan, to be checked by deployment validation, the debug run and the tests after activation. This record no longer governs them.
