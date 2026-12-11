# Checklist: report

<!-- With sdd-common.md. The tech lead approves before merging. -->

1. The build and test records it sums up are Approved or Partially approved, and the report agrees with them. It adds no result of its own.
2. The criteria counts match test.md, and departures match build.md. A defect gives its cause and why the existing tests missed it.
3. "What remains open" lists every step required after delivery, every failed or unchecked criterion, what stays unverified, follow-up stories or defects by key, and every unapproved change still open in the story's documents, by owner.
4. Deployment order and rollback limits cover data already changed, effects in other systems and activations, not only metadata.
5. The PR description comes from the report, names the story key, points to the story folder and says what remains open. Nothing private.
6. "What the templates missed" covers spec, plan, build, test and report, or says "Nothing".
