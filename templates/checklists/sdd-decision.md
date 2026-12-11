# Checklist: decision record

<!-- With sdd-common.md, except item 1: a decision record's Status may also be Superseded. The tech lead approves. -->

1. The first line is `Status: Draft`, `Status: Partially approved`, `Status: Approved` or `Status: Superseded`. Approved and Superseded are written by the tech lead, or by Claude only after the tech lead's yes to this record. No unapproved change alters the decision itself.
2. The number is the next free one in the decisions folder, and the file name matches the title.
3. It says exactly what it departs from, quoting the rule and its path, or says it departs from nothing.
4. An exception to the constitution says which principle, and why the principle can't be met.
5. The context gives checked facts with dates. No assumption is stated as a fact.
6. The options include following the rule as written, with why it was rejected.
7. The decision says exactly what it covers. It does not reach other stories or components unless it names them.
8. Every unverified point has a check, and the consequences say what happens if a check fails.
9. The design or plan that relies on it names the record, and so does any code it allows, such as a class running in system context.
10. A superseded record keeps its original text, and says when, why, by whom, and what replaces it.
