# Checklist: stories

<!-- With sdd-common.md. The PO approves. The architect uses this list to check dependencies and sizes in review. -->

1. Every story fits one spec, one plan and one PR, and can be deployed and rolled back on its own.
2. Every story can be tested alone, without a later story existing.
3. Every story delivers something a user or the PO can see, or is listed as a foundation story with its reason and how it is tested. Defects and technical stories are marked as such in Kind.
4. Every feature in the requirements maps to at least one story.
5. Every component in the design belongs to exactly one story. None is left out, unless listed with a reason.
6. Dependencies are named, point backwards in the delivery order, and form no cycle. Outside dependencies are named too.
7. No story waits on another story's unmerged work.
8. Keys are unique and follow the project's key.
9. Shared components have one owning story (and, on large projects, one owning team).
