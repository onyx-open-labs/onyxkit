# Data Model: OnyxKit PowerShell Bootstrapper

The bootstrapper has no service database. These records and states describe one local invocation and the tool-owned installation manifest.

## Action request

| Field | Type | Validation |
|---|---|---|
| `Action` | `Init` or `Update` | Exactly one explicit switch, or one interactive selection. Both switches fail before target/source work. Cancel ends without target changes. |
| `TargetRoot` | Absolute filesystem directory | Must resolve to the root of an existing local Git work tree and be writable. Reject unsupported providers, invalid paths and reparse-point traversal. |
| `Interactive` | Boolean | True only when neither switch is supplied and the supported host can read interactive input. Redirected input requires a switch. |

## Resolved source snapshot

| Field | Type | Validation |
|---|---|---|
| `Repository` | Constant string | `onyx-open-labs/onyxkit`. |
| `Branch` | `main` or `develop` | Prefer `main`; select `develop` only when resolving `main` fails. |
| `CommitSha` | Full commit SHA | Resolve once; archive and all staged files must use this exact SHA. |
| `PayloadRoot` | Private temporary directory | Extracted archive must have safe normalized relative paths and pass all mapping completeness checks. Remove after operation. |

## Payload file

| Field | Type | Validation |
|---|---|---|
| `SourcePath` | Relative repository path | Must be within one of the fixed source mappings in `plan.md`. |
| `DestinationPath` | Relative target path | Must be within the matching mapped destination and target root; no absolute, parent traversal, alternate data stream or link redirection. |
| `SourceHash` | SHA-256 | Computed after staging; used for equality and new installation baseline. |
| `CurrentHash` | SHA-256 or absent | Hash of an existing target regular file during preflight. |
| `PriorHash` | SHA-256 or absent | Previous manifest value used to identify local edits. |
| `Disposition` | Create, Replace, NoOp, Conflict | Derived before writes. Conflicts are preserved; no-op files are not rewritten. |

## Installation record (`.onyxkit/installation.json`)

| Field | Type | Validation |
|---|---|---|
| `schemaVersion` | Integer | Supported schema only; malformed/unknown state is unusable and triggers conservative conflict handling. |
| `repository` | String | Must equal `onyx-open-labs/onyxkit`. |
| `branch` | String | The branch that was resolved for the last completed install. |
| `commitSha` | Full SHA | Source revision associated with the state. |
| `files` | Map of relative destination path to SHA-256 | Paths must stay within managed mappings; hashes identify last installed managed content. |

The record is written atomically after eligible payload writes succeed. It must continue to flag an unresolved local conflict on a later update, and must not claim a conflict file contains the new source content.

## Invocation lifecycle

`Selected -> TargetValidated -> SourceResolved -> PayloadStagedAndValidated -> ConflictsEnumerated -> Applying -> Completed`

Early exits include `Cancelled`, `RejectedInput`, `TargetFailure`, `SourceFailure`, `PayloadFailure`, and `ConflictAwareFailure`. A write failure enters `RollingBack`, ending in `Restored` or `RecoveryRequired`. Success is reported only after payload and state operations complete; conflict warnings identify preserved conflict paths separately from successfully refreshed files.
