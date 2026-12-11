# Checklist: project.md

<!-- With sdd-common.md, except items 1, 10 and 11: project.md has no Status, no questions section and no unapproved changes. The tech lead approves changes in the PR; a change made for a story is on that story's branch. -->

1. The key matches the issue tracker's story key prefix.
2. The development org is named by alias only, with its organisation type. No org ID, URL or user name.
3. Every document path exists, or is a planned path for a document not written yet.
4. The base permission set is named, or marked TBD with what decides it.
5. Every TBD says what is needed and from whom.
6. Extra standards, if any, exist at the paths given and don't conflict with `docs/constitution.md`.
7. `project.local.md` is ignored by git, and nothing from it appears here.
8. The Org baseline gives, for every fact the stories rely on, what is expected, what was found, the date and how it was checked. A fact read in Setup names the role who read it. Any mismatch names the manual [AUTH] step and the role that fixes it.
9. Every test persona has its profile, role, access, time zone and locale, and whether it is active. Usernames and IDs are only in `project.local.md`. Every persona created, or whose profile, role or base access changed, was an [AUTH] step with a named authoriser. The baseline says how many personas can be active at once.
10. A change made to the org by hand outside any story is recorded in the Org baseline with its date and who made it.
