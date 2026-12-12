# Checklist: build

<!-- With sdd-common.md. The developer approves. -->

1. It names the plan and spec it was built from with their Status, the branch, the commits and the round. Earlier rounds are one line each, with commit and job IDs.
2. Every org check in plan section 3 has a result. Any conflict with the plan stopped the build, and what happened next is recorded.
3. Every component in plan 2.1 was built, or its absence is listed as a departure. Nothing was built outside the plan.
4. Every departure says what, why and who agreed. One that changes the plan is an unapproved change in the plan, named here by its number, and one that departs from the design involved the architect.
5. Local checks, deployment validation and deployment are kept apart, and each names the version it used.
6. Before every deployment, the gate was checked and recorded: every document the story relies on Approved, with no unapproved changes. Every deployment was checked afterwards: the expected components, and nothing else. Flows were deployed as Draft.
7. Every org change is listed with its action, target org alias, who did it, who authorised it by role, and the date. No credential value appears. No step the plan marks [AUTH] was taken without authorisation.
8. An activation follows a debug run, as a separate step.
9. A defect's test failed before the fix with the defect's symptom, not a compile error, and the run and the cause are recorded. A technical story's results before the change are recorded.
10. A data load used synthetic data, and gives counts read, loaded and rejected per object, the reasons, the reconciliation and the result of a second run.
11. Nothing not run is called passing. Only deployment and test-run IDs appear as evidence.
12. "Ready for test" names the deployed version, what is active and assigned, and what is not done.
13. No build round started while an unapproved change to a business rule or criterion was open.
14. The plan's platform-behaviour checks ran before the first deployment, and each result is recorded.
15. After every deployment that changed access, the persona check is recorded: the read-only results, which are required, and for each persona either the role who logged in, the pages opened and what they saw, or "Login not done (optional)".
16. Every change made to the org by hand outside a plan step is recorded in section 7, marked "Not a plan step". Every activation gives the debug run's result, or says it was not reported.
