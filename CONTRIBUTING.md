# Contributing Guide

This repository is intended to model a controlled Data DevOps workflow. Contributions should preserve that operating model.

## Working rules

- Git is the source of truth
- Do not make manual Snowflake changes in managed environments
- Use versioned migrations for structural changes
- Keep environment-specific overrides minimal
- Treat `sit`, `uat`, and `prod` promotion as controlled release events

## Branching model

- Create work in `feature/*`
- Promote through `dev`, `sit`, `uat`, and `prod`
- Use pull requests for every merge

## Pull request expectations

A good pull request should include:

- a short problem statement
- what changed
- target environment impact
- rollback or mitigation notes if relevant

## SQL migration rules

- Versioned migrations belong in `migrations/common/`
- Repeatable or environment-specific scripts should be used carefully
- Keep scripts idempotent where appropriate
- Use clear, stable naming such as `V1.3.0__add_customer_status.sql`

## dbt rules

- Keep business logic in dbt models where possible
- Add tests for important keys and not-null requirements
- Keep source definitions explicit

## Review and approvals

- `dev` requires engineering review
- `sit` requires integration approval
- `uat` requires release readiness approval
- `prod` requires final release approval
