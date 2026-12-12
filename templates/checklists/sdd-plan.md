# Checklist: plan

<!-- With sdd-common.md. The tech lead approves; the architect too if the plan departs from the design. -->

1. Every component traces to the spec and the design. Nothing beyond them (constitution principle 1).
2. The constitution table covers all twelve principles.
3. Every component has its exact path, matching the folder and suffix table in metadata.md.
4. Every acceptance criterion has at least one test or named check in the criteria map. An automated test is used wherever one can do the job; a criterion that only a manual check covers is marked "manual only", with why no automated test can.
5. Tests cover what testing.md requires for the kinds of change in the story: negative, boundary, bulk of 200, no-op, repeated run and permission cases in user mode; Jest states; callout mocks; Flow branches; data checks.
6. Every new field is in the base permission set, unless required at field level. No profile changes, and layout or record type assignments are handled without them.
7. Apex declares sharing, enforces user mode where user-facing, and states each entry point's contract.
8. Flows say their run context, are bulk-safe and are deployed as Draft. Activation is a separate [AUTH] step.
9. Callouts use credential names only, have a timeout, never follow uncommitted DML, and retry only idempotent calls.
10. A data load uses synthetic data in the development org, handles automation during the load, and says how it is reconciled and undone.
11. Org facts are checked read-only before build, including samples for metadata types new to the repository and the Org baseline facts the story relies on.
12. Every step that changes an org is marked [AUTH], including data for manual checks and its clean-up.
13. Every manual check is numbered, marked optional, and written in full so anyone can run it later: the criterion, setup, the test persona and its access, the role that runs it, action, expected result and clean-up. They use the project's test personas; a missing persona is created by `/sdd-project` first. Turning a persona on or off is a plan step marked [AUTH], with its clean-up, and never more personas active than the licences allow.
14. Rollback covers data already changed and effects in other systems, not only metadata.
15. Risks and what stays unverified are listed.
16. A defect has a test that fails before the fix, and says how it is run against the unfixed code without changing the org; or, if no test can show it, a manual check before the fix and why.
17. A technical story maps every "must not change" item to a test or check. Any existing test it changes says why its meaning is kept.
18. Any decision record the plan relies on is named, and is not Draft when the plan is approved. Anything the plan takes from an unapproved change in the spec, design or a decision record names that item.
19. Every platform behaviour the plan relies on, whether or not `docs/platform-facts.md` lists it, has a test or a read-only check that `/sdd-build` runs before the first deployment. Nothing in the plan contradicts a line in `docs/platform-facts.md`.
20. Every manual or [AUTH] step names the role that does it. Every [AUTH] step records that role's agreement with a date; optional manual checks and the optional persona login need none.
21. A deployment that changes access is followed by a persona check: read-only checks by the org checker, which are required; then, optionally, a named role logs in as each persona and opens the pages the story touches.
