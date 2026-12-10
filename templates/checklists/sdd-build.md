# Checklist: build

<!-- With sdd-common.md. The developer approves. -->

1. It names the Approved plan and spec it was built from, the branch and the commits.
2. Every org check in plan section 3 has a result. Any conflict with the plan stopped the build, and what happened next is recorded.
3. Every component in plan 2.1 was built, or its absence is listed as a departure. Nothing was built outside the plan.
4. Every departure says what, why and who agreed. One that changes the plan sent it back for a new approval, and one that departs from the design involved the architect.
5. Local checks, deployment validation and deployment are kept apart, and each names the version it used.
6. Every deployment was checked afterwards: the expected components, and nothing else. Flows were deployed as Draft.
7. Every org change is listed with its action, target org alias, who did it, who authorised it by role, and the date. No credential value appears. No step the plan marks [AUTH] was taken without authorisation.
8. An activation follows a debug run, as a separate step.
9. A defect's test failed before the fix with the defect's symptom, not a compile error, and the run and the cause are recorded. A technical story's results before the change are recorded.
10. A data load used synthetic data, and gives counts read, loaded and rejected per object, the reasons, the reconciliation and the result of a second run.
11. Nothing not run is called passing. Only deployment and test-run IDs appear as evidence.
12. "Ready for test" names the deployed version, what is active and assigned, and what is not done.
