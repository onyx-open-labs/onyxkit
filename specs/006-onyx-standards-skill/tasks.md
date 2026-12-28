# Tasks for Onyx Standards Skill

## Phase 1: Setup

**Wave 1 — repository baseline:**

- [x] **T001** Confirm the governing constitution, existing skill layout, missing resources and approved verification entry points · docs/constitution/constitution.md

**⟶ Wait for Wave 1 to finish, then:**

## Phase 2: Foundational

**Wave 2 — independent topic files:**

- [x] **T002** [P] Write constitution-aligned guidance for repository architecture · docs/standards/repository-architecture.md
- [x] **T003** [P] Write constitution-aligned guidance for coding · docs/standards/coding.md
- [x] **T004** [P] Write constitution-aligned guidance for testing · docs/standards/testing.md
- [x] **T005** [P] Write constitution-aligned guidance for error handling · docs/standards/error-handling.md
- [x] **T006** [P] Write constitution-aligned guidance for logging · docs/standards/logging.md
- [x] **T007** [P] Write constitution-aligned guidance for configuration security · docs/standards/configuration-security.md
- [x] **T008** [P] Write constitution-aligned guidance for documentation ai · docs/standards/documentation-ai.md
- [x] **T009** [P] Write constitution-aligned guidance for delivery review · docs/standards/delivery-review.md
- [x] **T010** [P] Write constitution-aligned guidance for dependency supply chain · docs/standards/dependency-supply-chain.md
- [x] **T011** [P] Write constitution-aligned guidance for contracts compatibility · docs/standards/contracts-compatibility.md
- [x] **T012** [P] Write constitution-aligned guidance for data migrations · docs/standards/data-migrations.md
- [x] **T013** [P] Write constitution-aligned guidance for release operations · docs/standards/release-operations.md

**⟶ Wait for Wave 2 to finish, then:**

**Wave 3 — authority and navigation:**

- [x] **T014** Create the authority and adoption index and map all 12 topics · docs/standards/README.md

**⟶ Wait for Wave 3 to finish, then:**

## Phase 3: User Story 1 - Find applicable standards

Files: .agents/skills/onyx-standards/SKILL.md

**Goal**: Contributors can discover the skill and select applicable standards.

**Independent Test**: Inspect skill metadata and follow its local links, including the missing guidance scenario.

### Tests

**Wave 4 — discovery baseline:**

- [x] **T015** [US1] Exercise skill discovery and all 12 links for FR-001, and establish the missing-skill baseline · .agents/skills/onyx-standards/SKILL.md

**⟶ Wait for Wave 4 to finish, then:**

**Wave 5 — context baseline:**

- [x] **T016** [US1] Check FR-002 with a missing constitution or topic, a non-.NET project and proposal-only guidance · .agents/skills/onyx-standards/SKILL.md

**⟶ Wait for Wave 5 to finish, then:**

### Implementation

**Wave 6 — shared skill procedure:**

- [x] **T017** [US1] Add the skill with local discovery, authority selection, planning, implementation, review and verification guidance for FR-001 through FR-005 · .agents/skills/onyx-standards/SKILL.md

**Checkpoint**: The skill can be discovered and used to select guidance in complete and incomplete repositories.

**⟶ Wait for Wave 6 to finish, then:**

## Phase 4: User Story 2 - Apply standards in scope

Files: None. This phase reads the shared skill from Phase 3.

**Goal**: Contributors can apply relevant rules when planning, implementing or reviewing.

**Independent Test**: Walk through a CLI contract change, a behavioural fix and a documentation-only review.

### Tests

**Wave 7 — planning walkthrough:**

- [x] **T018** [US2] Check FR-003 against a contract change with a policy conflict and unrelated boundaries · .agents/skills/onyx-standards/SKILL.md

**⟶ Wait for Wave 7 to finish, then:**

**Wave 8 — scoped work walkthrough:**

- [x] **T019** [US2] Check FR-004 against a behavioural fix and a review-only documentation request · .agents/skills/onyx-standards/SKILL.md

**Checkpoint**: Planning decisions, implementation scope and actionable review findings are supported.

**⟶ Wait for Wave 8 to finish, then:**

## Phase 5: User Story 3 - Report verification evidence

Files: None. This phase reads the shared skill from Phase 3.

**Goal**: Contributors can locate approved checks and report evidence and limitations.

**Independent Test**: Follow the skill for a repository with one selected check and one blocked check.

### Tests

**Wave 9 — evidence walkthrough:**

- [x] **T020** [US3] Check FR-005 with documented local commands, one blocked check and a compatibility implication · .agents/skills/onyx-standards/SKILL.md

**Checkpoint**: The skill supports honest reporting of outcomes, compatibility and assumptions.

**⟶ Wait for Wave 9 to finish, then:**

## Phase 6: Polish

**Wave 10 — final verification:**

- [x] **T021** Run metadata, link, adoption and whitespace checks and verify SC-001 through SC-003 · specs/006-onyx-standards-skill/tasks.md

## Dependencies & Execution Order

Setup precedes topic writing and indexing. The index precedes discovery and context baseline checks, which precede the shared skill. Planning, scoped work and evidence walkthroughs use the finished skill in order. Final validation follows all walkthroughs.

The 12 topic files in Wave 2 can be written independently. All other waves run in order.
