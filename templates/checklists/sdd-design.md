# Checklist: design

<!-- With sdd-common.md. The architect approves. -->

1. Every feature and rule in the requirements is covered by a design section, or listed as a question.
2. Nothing in the design goes beyond the requirements (constitution principle 1).
3. Declarative first: every use of Apex or a custom component says why the platform can't do the job (principle 3).
4. Every responsibility has exactly one owner in 4.1 (principle 4).
5. Every object and field has a type, a required level that follows metadata.md, and help text. Every relationship has its kind, required level and delete behaviour.
6. Every role has a licence, sharing defaults are set for every object, and access is through permission sets, never profiles (principle 5).
7. Every piece of system-context work is listed with its reason and scope, and needs a decision record.
8. Sensitive data is identified, with who may see it and how that is enforced.
9. Every integration has direction, authentication by credential names only, a contract, limits, and failure handling, with no secrets (principle 7).
10. Asynchronous work has a trigger, a size per run and visible failures. Nothing relies on a job ID as completion.
11. Volumes are stated, and every automation is bulk-safe at those volumes (principle 6).
12. Configuration an administrator changes says whether it is metadata in source, data per org or Setup only.
13. Data loads say how automation and validation behave during the load, and how a load is reconciled and undone.
14. No component makes a page an org or app default without saying it is a high-impact change.
15. Org facts the design depends on are listed as unverified.
16. The constitution check covers all twelve principles.
17. Every departure from a standard, exception to the constitution and piece of system-context work has a decision record, named in the design, and not Draft when the design is approved.
