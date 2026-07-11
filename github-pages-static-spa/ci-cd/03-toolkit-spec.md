# PowerShell Toolkit Specification

## Purpose
Define reusable PowerShell tools for CI/CD adoption and maintenance.

## Current Phase
1. v1 toolkit implementation is available.
2. This document remains the reference specification for current behavior and future iterations.

## Toolkit Scripts
1. new-project-wizard.ps1
- Interactive bootstrap wizard for greenfield project setup.

2. bootstrap-cicd.ps1
- Creates baseline CI/CD files and folders for selected profile.

3. configure-cicd.ps1
- Applies project-specific values to workflows, scripts, and config files.

4. validate-cicd.ps1
- Checks prerequisite files, parameters, and secret references.

5. run-local-release-check.ps1
- Mirrors CI release checks locally.

6. sync-template-updates.ps1
- Applies updates from template pack with optional dry-run and diff output.

## Wizard-Specific Requirements
1. Interactive mode is default behavior.
2. Provide summary preview before any write operation.
3. Generate a reusable project config file for future update scripts.
4. Do not collect secret values; collect secret names only.
5. Support `-WhatIf` and dry-run behavior.

## Parameter Model
1. projectName
2. sourceRepo
3. devTargetRepo
4. devBranch
5. mainBranch
6. devCname
7. prodCname
8. publishTokenSecretName
9. publishRepoSecretName

## Command Behavior Requirements
1. Support WhatIf mode.
2. Support dry-run for all mutating operations.
3. Emit deterministic output for CI parsing.
4. Fail fast on missing required inputs.
5. Preserve user-edited sections where possible.

## Template Tokenization Requirements
1. Use explicit placeholder tokens for replace operations.
2. Keep token map in one configuration file.
3. Validate unresolved tokens after configuration.
4. Follow canonical token definitions in architecture/github-pages-static-spa/ci-cd/06-template-token-schema.md.
5. Follow target-file token placement in architecture/github-pages-static-spa/ci-cd/07-template-file-inventory.md.

## Safety Requirements
1. Do not print secret values.
2. Do not overwrite existing files without explicit confirmation or force flag.
3. Produce a summary of files changed.

## Open Decisions
1. Config file format: JSON or YAML.
2. Template update strategy: in-place patch vs full file refresh.
3. Required minimum PowerShell version.
