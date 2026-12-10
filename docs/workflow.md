# Workflow: from business requirements to the story report

How work moves from a business need to a merged change. It applies to any Salesforce project, small or large. It names no project, org or tool setting: those live in each project's `project.md` and `project.local.md`. Repo-wide rules (commands, authorisation, git, the constitution and standards) are in `CLAUDE.md` and `docs/`.

Change this page only through a reviewed pull request.

## 1. Principles

- **A person starts every skill.** A skill runs only when a person runs it. Claude never starts one by itself, not even the next stage's.
- **Claude drafts; a person approves.** Skills only ever write `Status: Draft`. Only a person approves or signs off, and only a person merges (section 4).
- **Each stage reads only Approved input.** If an input document is not Approved, the skill stops and says which one.
- **Skills find documents through `project.md`.** No skill hard-codes a path. Skills and templates hold no project facts.
- **One story fits one spec, one plan and one PR.** `/sdd-stories` slices to that rule (section 5).
- **Nothing private is committed.** The repository is public. No org IDs, URLs, tokens or customer data in any committed file. Private project facts go in `projects/<KEY>/project.local.md`, which git ignores. Skills may read it, but never copy its contents into a committed file, a commit message or a PR. Reports may list deployment and test-run IDs as evidence, because they reveal nothing private. Record IDs of data or users, and org IDs, never go in.
- **Remote changes stop for authorisation.** A plan marks every step that changes an org (deployment, activation, data, permission assignment) with `[AUTH]`. A skill stops at each one and waits for a person to authorise it, naming the action and the target org.

## 2. Roles

| Role      | Does                                                                                                                                                                                                        |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| PO        | Owns the business need. Approves requirements, the story list (including any foundation story) and each spec. Decides every business rule.                                                                  |
| Architect | Owns the solution design. Approves the design, and any plan that departs from it. Checks the story list's dependencies and sizes in review.                                                                 |
| Tech lead | Owns the project setup and each plan. Checks in review that each spec can be built. Approves `project.md` changes in the PR, approves each plan and report, and merges each PR.                             |
| Developer | Builds each story with `/sdd-build`, authorises its org steps, and opens the PR. Approves no document.                                                                                                      |
| QA        | Checks in review that every spec criterion is testable. Tests each story with `/sdd-test` in the org against the spec, records the results and signs off the test part of the report. Approves no document. |

On a small project one person may hold several roles. The approvals stay separate steps, each recorded in the document or the PR.

## 3. Stages

Stage 0 and the three project-level stages run once per project, and again when scope changes. Stages 4 to 8 run once per story, and the tech lead's merge ends the story.

| #   | Stage        | Skill                | Run by    | Reads                                                           | Writes                                                             | Approved by                                         |
| --- | ------------ | -------------------- | --------- | --------------------------------------------------------------- | ------------------------------------------------------------------ | --------------------------------------------------- |
| 0   | Project      | `/sdd-project <KEY>` | Tech lead | `templates/project.md`; an existing `project.md`                | `projects/<KEY>/project.md`                                        | Tech lead, in the PR                                |
| 1   | Requirements | `/sdd-requirements`  | PO        | `project.md`; source material from the PO                       | Requirements (features, not stories)                               | PO                                                  |
| 2   | Design       | `/sdd-design`        | Architect | `project.md`; approved requirements                             | Solution design                                                    | Architect                                           |
| 3   | Stories      | `/sdd-stories`       | PO        | `project.md`; approved requirements and design                  | Story list, one entry per story                                    | PO                                                  |
| 4   | Spec         | `/sdd-spec`          | PO        | `project.md`; the story; approved requirements and design       | Spec for the story                                                 | PO                                                  |
| 5   | Plan         | `/sdd-plan`          | Tech lead | `project.md`; approved spec; approved design                    | Plan for the story                                                 | Tech lead (architect if it departs from the design) |
| 6   | Build        | `/sdd-build`         | Developer | `project.md`; approved plan                                     | Metadata, code and tests; build part of the report                 | None: `[AUTH]` steps authorised by the developer    |
| 7   | Test         | `/sdd-test`          | QA        | `project.md`; approved spec and plan; the deployed change       | Test part of the report                                            | None: QA signs off the test part                    |
| 8   | Report       | `/sdd-report`        | Developer | `project.md`; approved plan; build and test parts of the report | Rest of the report; the PR description                             | Tech lead, then merges                              |
| -   | Review       | `/sdd-review`        | Anyone    | Any one document, whatever its Status                           | Questions and answers in that document's "Questions and decisions" | Does not approve                                    |

Every skill also reads `docs/constitution.md`, the standards in `docs/standards/` that apply to its work, and any extra standards `project.md` lists.

Notes on each stage:

0. **Project.** Creates `projects/<KEY>/` and `project.md` from the template, `<KEY>` being the story key prefix. It works before any requirements exist: anything not yet decided stays a clear placeholder. If the folder exists, it updates it and shows the difference. `project.md` is a config file with no Status; its changes are reviewed in the PR. It says where the project's documents are, names its development org by alias, and lists any standards the project adds to the repo-wide ones.
1. **Requirements.** Describes features, not stories. If `project.md` is missing, it follows the `/sdd-project` steps first; those steps live only in that skill.
2. **Design.** Answers how the features will be built, and records the decisions the stories depend on.
3. **Stories.** Slices each feature into stories using the design, to the sizing rules in section 5. Records dependencies and a delivery order.
4. **Spec.** Business only: the story, acceptance criteria in plain business language, the business rules, and what is out of scope. It later becomes the Jira story. It names no components, metadata or API names. Business rules come from the PO; the skill lists open questions instead of filling gaps.
5. **Plan.** Planning only, and where all technical detail goes: how the spec will be built, with components, metadata and API names, order, tests, the constitution principles it touches, the technical checks from the standards (such as no profile changes), and every `[AUTH]` step. Nothing is built before it is Approved.
6. **Build.** Builds the metadata, code and Apex tests the plan lists, runs the local checks, then validates and deploys to the development org. It stops at every `[AUTH]` step. It records local checks, validation and deployment in the build part of the report, each kept apart.
7. **Test.** Runs all the tests in the org, and does the manual checks against each acceptance criterion in the spec. It records each result, and what was not run and why. Manual checks that change org data are `[AUTH]` steps. A failure goes back to `/sdd-build`; a failure that shows the spec or plan is wrong goes back to that stage for a new approval. Tests are never weakened to make a run pass. When the results are complete, QA signs off the test part with a line naming QA and the date.
8. **Report.** Finishes the report, writes the PR description from it, and lists anything the templates did not fit, so the templates can be improved. The tech lead approves the report and merges.

The report is a separate document from the plan. The plan says what was intended; the report says what happened.

## 4. Statuses, approvals and review

- Every workflow document has a `Status` as its first line: **Draft** or **Approved**. There are no other values. `project.md` and `project.local.md` have no Status.
- Decision records are the one exception: their Status is **Approved** or **Superseded**.
- A skill writes Draft. Only a person approves: the line records their role and the date, never Claude. Approval happens in the PR or in a commit.
- Claude may write an approval or a sign-off line only after asking, and only when the person says yes to that one document. A yes covers that document alone.
- An amended Approved document goes back to Draft until a person approves it again. Documents built from it are then checked against the change.
- QA's sign-off on the test part of the report is a line naming QA and the date, not a Status. The tech lead still approves the report.

### `/sdd-review`

- Runs in a fresh session, so it has not seen how the document was drafted.
- Works on any one document, whatever its Status, and never changes a Status.
- Asks numbered questions. Each has a recommended answer, so the person can accept or overrule it quickly.
- Writes the questions, and the person's answers, into the reviewed document's own "Questions and decisions" section. An Approved document goes back to Draft only if the answers change its content.
- Never decides a business rule. A question that needs one is marked for the PO.
- On a story list, the architect uses it to check dependencies and sizes.
- On a spec, the tech lead uses it to check the spec can be built, and QA to check every criterion is testable. Neither approves the spec.

## 5. Sizing a story

`/sdd-stories` applies these rules. A story that breaks one is split or merged.

- **One spec.** The acceptance criteria fit in a single spec, without sections that stand alone.
- **One plan.** One developer can build it without waiting on another story's unmerged work.
- **One PR.** The change is small enough to review in a sitting, and can be deployed and rolled back on its own.
- **Testable alone.** It has criteria QA can check without the next story existing.
- **Delivers something visible.** A story is a slice of behaviour a user or the PO can see, not a layer such as "all the fields".
- **Foundation exception.** Groundwork that several stories need may go in the first story that needs it, or in a foundation story of its own when no single story fits. A foundation story must still be testable alone, and the PO approves it as a foundation story by name in the story list.
- **Dependencies are named.** Each story lists the stories it needs first.

## 6. Large projects: many teams, many stories

The stages and rules are the same. What changes is who owns what, and how stories are kept from colliding.

- **Several projects, or one with areas.** Give each team its own key and `projects/<KEY>/` when teams release independently. Use one key with named feature areas when they release together.
- **Requirements by feature area.** Each area has one PO. Shared rules are written once and referred to, not copied.
- **One design owner.** The architect owns the cross-team design: shared objects, security model, integrations, naming. Team-level design sections sit under it and need the architect's approval where they touch shared parts.
- **Shared components have one owning story and one owning team.** Other stories depend on it, and do not redefine it. This includes shared permission sets, shared test utilities and shared metadata.
- **Stories carry dependencies and a delivery order.** The PO approves each story list; the architect checks dependencies, sizes and the order across teams in review.
- **Plans check for overlap.** `/sdd-plan` lists the components a story touches, so two stories changing the same component are seen before build, not at merge.
- **Review earns its cost.** Run `/sdd-review` on requirements, design and the story list before stories are handed out. A mistake there is repeated in every story.
- **Waves.** Release stories in waves. A later wave is specified when the earlier one is nearly built, so specs are not written against assumptions that will change.
- **One story, one branch, one PR, still.** Merge order follows the story dependencies.
- **Releases are outside this workflow.** Deploying beyond the development org, to sandboxes or production, is a release step authorised by the tech lead.

## 7. Where things live

| What                       | Where                                                                                     |
| -------------------------- | ----------------------------------------------------------------------------------------- |
| This page                  | `docs/workflow.md`                                                                        |
| Repo-wide rules            | `CLAUDE.md`                                                                               |
| Constitution and standards | `docs/constitution.md`, `docs/standards/`; extra project standards listed in `project.md` |
| Skills                     | `.claude/skills/sdd-<name>/SKILL.md`                                                      |
| Templates                  | `templates/<name>.md`, plain names, one per document type                                 |
| Project                    | `projects/<KEY>/project.md`, which says where every other document is                     |
| Private project facts      | `projects/<KEY>/project.local.md`, ignored by git                                         |
