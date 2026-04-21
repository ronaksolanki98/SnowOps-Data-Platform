# Architecture Notes

## Core release flow

`Developer -> Bitbucket -> Bitbucket Pipeline -> PGH Runner -> SchemaChange -> Snowflake`

## Operating rules

- Git is the source of truth
- Snowflake reflects Git
- Manual changes are not allowed
- Promotions follow `feature -> dev -> sit -> uat -> prod`
- Scheduling is handled outside CI/CD through JAMS or Snowflake Tasks

## Environment ownership

- DEV: engineering validation
- SIT: integration validation with approval gate
- UAT: business validation
- PROD: live service
