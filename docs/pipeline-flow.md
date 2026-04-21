# CI/CD Pipeline Flow

This document explains the practical execution flow for Snowflake schema deployment and later dbt promotion.

## Release sequence

1. A developer creates a migration or dbt change in a feature branch.
2. The change is pushed to Bitbucket.
3. A pull request is raised.
4. CI validation runs.
5. The change is reviewed and approved.
6. The branch is merged into the environment branch.
7. Bitbucket triggers the deployment pipeline.
8. The PGH runner executes the deployment job.
9. SchemaChange deploys pending schema changes.
10. In Phase 2, dbt build or dbt run is executed after schema deployment.

## Validation intent

CI should answer these questions before merge:

- does the migration package follow naming rules
- is the script set complete
- are required files present
- can dbt parse and test successfully in later phases

## Deployment intent

CD should answer these questions at deployment time:

- what environment am I targeting
- which approved changes are still pending
- did deployment complete successfully
- what audit trail was recorded
