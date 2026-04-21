# Snowflake Data DevOps Platform

A Git-driven reference project for managing Snowflake schema changes, dbt transformations, and environment promotion through a controlled CI/CD process.

This repository is designed for architecture reviews, engineering handover, and team onboarding. It shows how to run a Snowflake data platform where:

- Openflow handles ingestion
- Parser standardizes incoming files
- Snowflake Bronze stores raw data
- Snowflake Silver stores cleaned data
- Snowflake Gold stores business-ready datasets
- Git controls what gets deployed and when

## Executive Summary

The platform was redesigned to solve a practical delivery problem:

- DEV, SIT, and UAT schemas were drifting
- Manual Snowflake changes were bypassing any real release control
- UAT failures were happening because the environment structure did not match what testing expected

The answer was to move to a Data DevOps model:

- Git is the source of truth
- Snowflake reflects Git
- No manual changes are allowed in managed environments
- SchemaChange handles Snowflake DDL deployment
- dbt follows the same promotion path in Phase 2
- Scheduling is handled separately through JAMS or Snowflake Tasks in Phase 3

## Architecture At A Glance

```text
Developer -> Bitbucket -> Pipeline -> PGH Runner -> SchemaChange -> Snowflake
```

```mermaid
flowchart LR
    A["Developer"] --> B["Bitbucket"]
    B --> C["CI/CD Pipeline"]
    C --> D["PGH Self-Hosted Runner"]
    D --> E["SchemaChange"]
    E --> F["Snowflake"]
    F --> G["Bronze"]
    G --> H["Silver"]
    H --> I["Gold"]
```

## Table of Contents

1. [Problem Statement](#problem-statement)
2. [Why DevOps Is Required In Data Platforms](#why-devops-is-required-in-data-platforms)
3. [End-to-End System Flow](#end-to-end-system-flow)
4. [DevOps Transformation](#devops-transformation)
5. [DevOps Architecture](#devops-architecture)
6. [CI/CD Pipeline Flow](#cicd-pipeline-flow)
7. [Branching Strategy And Promotion](#branching-strategy-and-promotion)
8. [SchemaChange Deep Explanation](#schemachange-deep-explanation)
9. [PGH Servers Execution Layer](#pgh-servers-execution-layer)
10. [Technology Deep Dive](#technology-deep-dive)
11. [Environment Strategy](#environment-strategy)
12. [Key DevOps Principles](#key-devops-principles)
13. [Build And Execution Plan](#build-and-execution-plan)
14. [Repository Layout](#repository-layout)
15. [Quick Start](#quick-start)
16. [Promotion Example](#promotion-example)
17. [Final Outcome](#final-outcome)
18. [Roadmap](#roadmap)

## Problem Statement

This project solves a common enterprise data platform issue: unmanaged change.

In the original operating model:

- Snowflake changes were made manually
- Environments evolved differently over time
- Testing results were unreliable because structure mismatch was treated as a test failure
- Jenkins was being stretched into areas where it should not be used, especially scheduling

That created avoidable friction:

- UAT failed for the wrong reasons
- Engineering teams lost confidence in environment parity
- Root-cause analysis took longer than it should
- Auditability was weak

## Why DevOps Is Required In Data Platforms

A data platform is not just storage. It is a software system made of schemas, tables, views, procedures, file formats, grants, and transformation logic. Those assets need the same delivery discipline as application code.

Without DevOps controls:

- there is no reliable source of truth
- the same change is implemented differently by different people
- testing environments stop representing production
- change history becomes tribal knowledge

With DevOps controls:

- every change is reviewed
- every promotion is traceable
- every environment is aligned through the same release process
- rollback and recovery become manageable

## End-to-End System Flow

The platform has two related flows:

- business data flow
- deployment flow

### Business data flow

`Openflow -> Parser -> Bronze -> Silver -> Gold`

### Step-by-step data movement

1. Openflow receives files from upstream systems.
2. Files land in the agreed ingestion pattern.
3. The parser converts fixed-width or delimited records into structured rows.
4. Bronze tables store raw or lightly standardized data for lineage and replay.
5. Silver models clean, type, validate, and normalize the data.
6. Gold models shape the data into reporting and business-facing structures.

### Real-world example

A daily policy file is delivered from a source system:

- Openflow receives the file
- Parser splits fields by delimiter or position
- Bronze stores the raw payload and file metadata
- Silver fixes data types and rejects malformed records
- Gold produces a clean dataset for reporting and downstream analytics

## DevOps Transformation

The redesign replaces manual deployment habits with a release process teams can trust.

### New model

- Git-driven deployment
- decoupled execution architecture
- phased rollout
- branch-based promotion
- environment approvals
- no manual changes in Snowflake

### Why the new model is better

It makes release behavior predictable. The approved repository state becomes the contract. Teams stop asking whether a table was manually changed in UAT and start focusing on actual application or data issues.

## DevOps Architecture

Core release path:

`Developer -> Bitbucket -> Pipeline -> PGH Runner -> SchemaChange -> Snowflake`

### Developer

Developers create migration scripts, dbt models, and supporting configuration in feature branches. They do not apply direct changes in shared Snowflake environments.

### Bitbucket

Bitbucket is used for:

- version control
- pull requests
- approvals
- branch policies
- pipeline triggers

### CI/CD pipeline

The pipeline coordinates validation and deployment:

- CI validates change quality before merge
- CD deploys approved changes to the correct environment
- promotion happens through controlled branch movement

### PGH runner

The PGH server is a self-hosted runner that executes the real deployment commands inside the enterprise network boundary. This is important when Snowflake is reachable only through PrivateLink or tightly controlled routes.

### SchemaChange

SchemaChange is the Snowflake DDL deployment engine. It reads approved SQL migrations from Git and applies only the missing changes to the target environment.

### Snowflake

Snowflake is the target platform that hosts:

- ingestion landing structures
- Bronze, Silver, and Gold layers
- change history tracking
- dbt-managed transformation objects in later phases

## CI/CD Pipeline Flow

The actual release sequence is straightforward and enforceable:

1. A developer creates or updates a SQL migration in a feature branch.
2. The change is pushed to Bitbucket.
3. A pull request is raised.
4. CI validation runs checks before merge.
5. Reviewers approve the change.
6. The branch is merged into the target environment branch.
7. Bitbucket triggers the deployment pipeline.
8. The PGH runner starts the deployment job.
9. SchemaChange checks Snowflake change history.
10. Only the missing approved changes are applied.
11. Snowflake is updated and the deployment result is recorded.

## Branching Strategy And Promotion

Promotion path:

`feature -> dev -> sit -> uat -> prod`

### Branch purpose

- `feature`: isolated change development
- `dev`: technical integration and initial validation
- `sit`: system integration validation
- `uat`: business-facing validation
- `prod`: live release branch

### Why approvals are required

- to prevent accidental promotion
- to enforce review discipline
- to separate coding from release authority
- to make ownership clear in shared environments

### Rick's role in SIT

Rick acts as the SIT gatekeeper. That means promotion into SIT is an intentional decision, not an automatic convenience. Rick checks whether dependencies are aligned, whether the package is ready for cross-system testing, and whether it should proceed to the next stage.

This reduces noise later in UAT, where teams should be validating business outcomes instead of uncovering obvious integration defects.

## SchemaChange Deep Explanation

SchemaChange is the main control point for Snowflake schema deployment.

### What it does internally

- reads migration scripts from Git
- identifies ordered versioned files
- connects to Snowflake using a service account
- checks the change history table
- finds scripts that have not yet been applied
- deploys only those scripts
- records the execution results

### How it compares Git and Snowflake

SchemaChange compares migration history, not just object text.

- Git contains the approved migration sequence
- Snowflake contains the executed migration history
- the difference between those states is the deployment delta

### What delta deployment means

If Git has `V1`, `V2`, `V3`, and `V4`, and Snowflake has already executed `V1`, `V2`, and `V3`, then SchemaChange deploys only `V4`.

### Why delta deployment is safer

- less blast radius
- faster deployments
- easier troubleshooting
- stronger audit history
- lower risk of unintentionally recreating stable objects

## PGH Servers Execution Layer

PGH servers are self-hosted execution nodes used by Bitbucket Pipelines.

### Why Bitbucket does not execute directly

- Snowflake access may be limited to PrivateLink
- enterprise credentials should stay inside controlled boundaries
- tool versions are easier to standardize on self-hosted runners

### What runs on PGH servers

- Python
- SchemaChange
- SnowSQL
- dbt in Phase 2
- secure environment variables and connection profiles

## Technology Deep Dive

### Openflow

Openflow is responsible for getting source files into the platform. It sits at the start of the ingestion path and ensures files are available for parsing and loading.

### Parser

The parser handles:

- fixed-width file parsing
- delimited file parsing
- field mapping
- malformed record handling

Parsing failures usually happen when source contracts change quietly, delimiters break, headers change, or row lengths become inconsistent.

### Snowflake

Snowflake is the core cloud data platform in this design.

Why it fits here:

- strong support for analytical workloads
- clean separation of storage and compute
- good alignment with SQL-based DevOps tooling
- easy fit for layered Bronze, Silver, and Gold design

### dbt

dbt manages transformation logic as code.

Its role in Phase 2:

- define Silver and Gold models
- run tests before promotion
- standardize SQL transformations
- document dependencies and lineage

### SchemaChange

SchemaChange is used because it is:

- simple to operationalize
- migration-aware
- auditable
- well suited to controlled Snowflake DDL rollout

### Bitbucket

Bitbucket provides source control and pipeline triggers. It is the place where approvals, review history, and branch discipline are enforced.

### CI/CD

CI and CD solve different problems:

- CI proves a change is fit to merge
- CD proves an approved change can be deployed predictably

Separating them matters because a change can be valid for review and still not yet be approved for release.

### PGH Servers

PGH servers are enterprise-controlled runners that perform deployment execution and keep runtime dependencies inside the approved network boundary.

### PrivateLink

PrivateLink provides private connectivity to Snowflake. In enterprise environments, this often becomes the deciding factor for why self-hosted runners are required.

### JAMS / Snowflake Tasks

Scheduling is deliberately separated from deployment.

- CI/CD promotes change
- JAMS or Snowflake Tasks run recurring jobs

Jenkins is not used for ongoing scheduling in this design because release orchestration and operational scheduling are different responsibilities.

## Environment Strategy

Environment path:

`DEV -> SIT -> UAT -> PROD`

### DEV

Developer integration and initial technical validation.

### SIT

Cross-system validation and integration testing.

### UAT

Business validation and release confidence testing.

### PROD

Live business environment.

### Why consistency matters

If structures differ between environments, teams waste time debugging the environment instead of the change. Consistent promotion keeps testing honest.

## Key DevOps Principles

### Git as source of truth

Every managed change starts in the repository.

### No manual changes

Manual edits in managed Snowflake environments create drift and are therefore blocked by design.

### Separation of concerns

- Git stores intent
- CI validates changes
- runners execute jobs
- SchemaChange deploys DDL
- dbt manages transformation logic
- JAMS or Snowflake Tasks handle scheduling

### Incremental deployment

Only approved changes not yet applied are deployed.

### Auditability

Pull requests, pipeline runs, and Snowflake history tables together provide a full delivery trail.

## Build And Execution Plan

1. Register PGH runners and validate network reachability to Snowflake.
2. Set up the Bitbucket repository with branch protection and approval rules.
3. Create or import the baseline Snowflake structures.
4. Convert the approved baseline into versioned migration scripts.
5. Configure per-environment SchemaChange settings.
6. Implement CI validation and deployment pipelines.
7. Test deployment in DEV.
8. Promote into SIT with approval.
9. Validate in UAT before production release.
10. Add dbt deployment in Phase 2.
11. Add JAMS or Snowflake Tasks in Phase 3.

## Repository Layout

```text
.
├── .env.example
├── .gitignore
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── bitbucket-pipelines.yml
├── config/
│   ├── schemachange-config.dev.yml
│   ├── schemachange-config.prod.yml
│   ├── schemachange-config.sit.yml
│   └── schemachange-config.uat.yml
├── dbt/
│   ├── dbt_project.yml
│   ├── profiles.yml.example
│   └── models/
│       ├── bronze/
│       ├── gold/
│       ├── silver/
│       └── sources.yml
├── docs/
│   ├── architecture.md
│   ├── pipeline-flow.md
│   └── runbook.md
├── migrations/
│   ├── common/
│   ├── prod/
│   ├── sit/
│   └── uat/
└── scripts/
    ├── run_dbt.sh
    └── run_schemachange.sh
```

## Quick Start

### Prerequisites

- Bitbucket repository and pipeline access
- registered PGH self-hosted runner
- Snowflake service account
- Snowflake network connectivity through approved routes
- Python 3.11 or later
- `schemachange`
- `snowflake-connector-python`
- `dbt-core` and `dbt-snowflake` for Phase 2

### Environment variables

Copy the values from `.env.example` into your deployment secret store or runner configuration.

Required values include:

- `SNOWFLAKE_ACCOUNT`
- `SNOWFLAKE_USER`
- `SNOWFLAKE_PASSWORD`
- `SNOWFLAKE_ROLE`
- `SNOWFLAKE_WAREHOUSE`
- `DBT_DATABASE`

### Local validation example

```bash
chmod +x scripts/run_schemachange.sh
./scripts/run_schemachange.sh dev
```

## Promotion Example

Example scenario: add a new nullable column to the Silver customer transactions table.

1. Create a feature branch.
2. Add a new versioned SQL migration in `migrations/common/`.
3. Push the branch and raise a pull request.
4. Reviewers validate naming, compatibility, and promotion impact.
5. Merge into `dev` to deploy to DEV.
6. After testing, promote to `sit` with Rick approval.
7. Promote to `uat` after integration sign-off.
8. Promote to `prod` only after business validation completes.

## Final Outcome

When implemented properly, this operating model gives the team:

- no schema drift across managed environments
- more stable UAT cycles
- repeatable deployments
- clear release ownership
- better auditability
- easier rollback and recovery planning

## Roadmap

### Phase 2

- add dbt tests and documentation generation
- run dbt validation in CI
- promote dbt models using the same branch path

### Phase 3

- integrate JAMS or Snowflake Tasks for scheduling
- separate release orchestration from runtime scheduling
- scale the pattern across more datasets and domains

## Related Docs

- [Architecture notes](docs/architecture.md)
- [Pipeline flow](docs/pipeline-flow.md)
- [Runbook](docs/runbook.md)
- [Contribution guide](CONTRIBUTING.md)
