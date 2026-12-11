# Checklist: requirements

<!-- With sdd-common.md. The PO approves. Questions about business rules are for the PO. -->

1. Business language only: no Salesforce objects, fields, API names, components or feature names.
2. Every goal can be observed or measured.
3. Every role that acts in the process or a feature is in People, including outside parties.
4. Every item the process or features mention is in the glossary, with one meaning.
5. Features describe needs, not stories or solutions. Each names its roles, process steps, rules and priority.
6. Every process step belongs to at least one feature.
7. Every rule has a value, says where it applies, and says whether an administrator must be able to change it.
8. Every rule is used by at least one feature.
9. Reporting, other systems and data to bring in are each either covered or removed because they don't apply.
10. Every non-functional line is answered, even if only "None known". Sensitive data says who may see it.
11. Out of scope covers what readers would otherwise expect.
12. No example uses real customer or personal data.
13. An unapproved change to a business rule is marked for the PO: `/sdd-build` can't start for any story until the PO settles it.
