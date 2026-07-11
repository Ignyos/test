# Adoption Playbooks

## Purpose
Provide stepwise adoption guidance for existing and greenfield static SPA projects.

## Current Phase
1. Planning Phase only.
2. Playbook steps are execution guidance for later implementation.

## Playbook 1: Existing Project Retrofit
1. Inventory current workflows and scripts.
2. Choose CI/CD profile combination.
3. Configure toolkit inputs.
4. Generate and apply templates.
5. Run validation checks.
6. Execute first dev publish.
7. Execute first tag-driven release dry run.

## Playbook 2: Greenfield Bootstrap
1. Initialize repository structure and docs publish source.
2. Select profile defaults.
3. Run bootstrap and configure scripts.
4. Set up GitHub secrets and Pages settings.
5. Validate and run first dev deployment.
6. Validate release workflow.

## Dual-Repo Dev Profile Specific Steps
1. Create dev target repo with Pages enabled.
2. Configure source repo secrets for cross-repo publish.
3. Validate CNAME write behavior in dev workflow.
4. Confirm published output lands in target repo root.

## Exit Criteria
1. Dev push deployment works end-to-end.
2. Release tag workflow works end-to-end.
3. Rollback procedure is documented and tested.
4. Ownership and maintenance responsibilities are defined.
