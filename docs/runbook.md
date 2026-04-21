# Runbook

This runbook is a practical guide for operating the project.

## Before first deployment

- confirm the PGH runner is online
- confirm Snowflake connectivity over the approved network path
- confirm service account credentials are loaded in the runner secret store
- confirm the target database exists
- confirm the `CHANGE_LOG.SCHEMACHANGE_HISTORY` table can be created

## Deployment commands

### SchemaChange

```bash
./scripts/run_schemachange.sh dev
./scripts/run_schemachange.sh sit
./scripts/run_schemachange.sh uat
./scripts/run_schemachange.sh prod
```

### dbt

```bash
./scripts/run_dbt.sh dev
```

## If a deployment fails

1. identify the failing migration or model
2. check pipeline logs
3. check SchemaChange history in Snowflake
4. fix the underlying issue in Git
5. redeploy through the same pipeline path

Do not patch the target environment manually just to get the pipeline green. That recreates drift.

## Rollback approach

This project assumes controlled forward fixes where possible.

- revert the Git change if it has not been promoted further
- create a compensating migration if the change has already been applied in shared environments
- promote the corrective change through the normal path
