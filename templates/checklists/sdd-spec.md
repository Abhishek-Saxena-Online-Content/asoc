# Checklist: spec

<!-- With sdd-common.md. The PO approves. In review, the tech lead checks items 9 and 10, and QA checks items 4 to 8, 13 and 14. Neither approves. -->

1. Business only: no objects, fields, API names, components, metadata or Salesforce feature names.
2. The story sentence names a role from the requirements, a capability and a benefit.
3. Every business rule has a source: a requirement rule, an answered question, or the PO.
4. Every criterion names who acts, what they do and what they see, and can be checked by QA.
5. Criteria cover what is allowed and what is refused, boundaries, empty or missing values, many records at once, and who can and can't act, as they apply.
6. Every role used in the criteria is defined in business terms.
7. Messages users see are given word for word.
8. Optional blocks for screens, reports, other systems and data loads are present when the story has them, and cover failure cases.
9. Nothing in the spec is impossible or unsafe to build on the platform, as the design stands and as `docs/platform-facts.md` records it. A criterion a listed behaviour makes impossible is a question for the PO.
10. The spec stays within its row in stories.md. Anything beyond it is out of scope or a question.
11. Out of scope names later stories by key.
12. A foundation story says what later stories rely on and how it is tested alone.
13. A defect says what happens now, what should happen with its source, how to reproduce it, and who is affected. The steps to reproduce are a criterion. Without an approved criterion or rule behind "what should happen", it is new behaviour for the PO, not a defect.
14. A technical story says why it is needed in terms the PO can weigh, and every "must not change" item is a criterion.
15. An unapproved change to a business rule or criterion is marked for the PO: `/sdd-build` can't start until the PO settles it.
