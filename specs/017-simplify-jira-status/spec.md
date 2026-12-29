# Feature Specification: Simplify Jira status updates in OnyxKit Build

**Source**: https://onyxdigital.atlassian.net/browse/OK-26

**Feature Branch**: `feat/OK-26-simplify-jira-status-updates`

**Created**: 2026-12-29

**Status**: Draft

**Input**: User description: Simplify Jira status updates in OnyxKit Build so the Kanban board shows whether a build is underway, needs review, or is done.

## User Scenarios & Testing

### User Story 1 - See active build work (Priority: P1)

As a developer viewing the Kanban board, I can identify issues whose build work is actively underway from their shared active status, while the existing phase names continue to describe the work being performed.

**Why this priority**: The board must make active work immediately visible throughout the build.

**Independent Test**: Start or resume each active build phase and observe the issue's Jira status.

**Acceptance Scenarios**:

1. **Given** a build is starting or resuming Specify, Plan, Tasks, Implement, or Converge, **When** active work begins, **Then** the issue is In Progress.
2. **Given** an issue is already In Progress, **When** active work starts or resumes, **Then** the workflow keeps the issue In Progress without a redundant status transition.

### User Story 2 - See work waiting for review or blocked (Priority: P1)

As a developer viewing the Kanban board, I can identify a build that has paused for review or a blocker so I can focus on issues that need attention.

**Why this priority**: Paused work needs a distinct board status to make the next action clear.

**Independent Test**: Pause a build at a review gate and at a blocker, and observe the issue's Jira status for both cases.

**Acceptance Scenarios**:

1. **Given** a build reaches a review gate, **When** the workflow pauses for review, **Then** the issue is In Review.
2. **Given** a build encounters a blocker that pauses the workflow, **When** the workflow records the pause, **Then** the issue is In Review.
3. **Given** an issue is already In Review, **When** it pauses at another review gate or blocker, **Then** the workflow keeps the issue In Review without a redundant status transition.
4. **Given** a paused build resumes active work, **When** work restarts, **Then** the issue is In Progress.

### User Story 3 - Hand finished build work over for final approval (Priority: P1)

As a developer, I can hand a finished build to an approver with the issue clearly marked for review, while leaving the final Done decision to approval.

**Why this priority**: Build completion is the handover to final approval, not approval itself.

**Independent Test**: Finish the build workflow and confirm the issue is In Review and not Done.

**Acceptance Scenarios**:

1. **Given** all build phases have finished and the change is ready for final approval, **When** the build workflow completes, **Then** the issue is In Review.
2. **Given** the build workflow completes, **When** the final handover is made, **Then** the issue does not move to Done solely because build work finished.
3. **Given** the issue is already In Review at final handover, **When** the build workflow completes, **Then** it remains In Review without a redundant transition.

### Edge Cases

- A phase is retried or resumed while the issue already has its target status; preserve that status and do not issue a duplicate transition.
- A phase pauses while the issue is already In Review; preserve that status and do not issue a duplicate transition.
- A required destination is unavailable or the transition fails; surface the failure and do not report the workflow as having reached the target status.
- Build completion occurs while final approval is still pending; leave the issue in In Review rather than Done.

## Requirements

### Functional Requirements

- **FR-001**: OnyxKit Build MUST set an issue to In Progress when active work starts or resumes in Specify, Plan, Tasks, Implement, or Converge.
- **FR-002**: OnyxKit Build MUST set an issue to In Review when the workflow pauses at a review gate or because of a blocker.
- **FR-003**: OnyxKit Build MUST return an issue to In Progress when active work resumes after a review pause or blocker.
- **FR-004**: OnyxKit Build MUST set an issue to In Review when the build workflow finishes and hands the change over for final approval.
- **FR-005**: OnyxKit Build MUST NOT move an issue to Done solely because the build workflow finishes.
- **FR-006**: Before making a Jira status transition, OnyxKit Build MUST check the issue's current status and skip the transition when it already matches the target status.
- **FR-007**: OnyxKit Build MUST preserve the five named phases: Specify, Plan, Tasks, Implement, and Converge.
- **FR-008**: OnyxKit Build MUST report a failed or unavailable required status transition as a blocker and MUST NOT claim the target status was reached.

### Key Entities

- **Build phase**: One of Specify, Plan, Tasks, Implement, or Converge, with active work that can start, resume, pause for review, or pause for a blocker.
- **Jira issue status**: The board-visible state of a build issue: In Progress for active work, In Review for a pause or final approval handover, and Done only after a separate approval outcome.

## Success Criteria

### Measurable Outcomes

- **SC-001**: In every active-work scenario across the five named phases, the issue is In Progress when work begins or resumes.
- **SC-002**: In every review-gate or blocker-pause scenario, the issue is In Review while the workflow is paused.
- **SC-003**: In every completed-build handover scenario, the issue is In Review and is not marked Done by build completion alone.
- **SC-004**: When the current status already matches the intended target, the workflow performs zero redundant status transitions.
- **SC-005**: Every failed required transition is reported, and no workflow report claims the target status was reached after that failure.

## Assumptions

- Jira has the shared In Progress and In Review statuses configured and the build workflow can transition the issue to each status when needed.
- Final approval is outside build completion; a separate approval decision determines whether the issue later moves to Done.
- The workflow's existing phase names and ordering remain unchanged.

## Non-goals

- Changing Jira workflow configuration or creating new Jira statuses.
- Changing the build phase names or their order.
- Automatically approving work or moving an issue to Done.
- Changing the content or timing of phase reports and token usage reports.
