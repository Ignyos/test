# Implementation Kickoff Checklist

## Purpose
Define the minimum documentation readiness required before implementing the greenfield wizard and CI/CD template tooling.

## Current Phase
1. Planning-to-implementation transition gate.
2. This checklist is documentation-only.

## Required Inputs (Must Be Complete)
1. CI/CD profile definitions finalized:
- architecture/github-pages-static-spa/ci-cd/01-cicd-profiles.md

2. GitHub setup boundaries finalized:
- architecture/github-pages-static-spa/ci-cd/02-github-setup-checklist.md

3. Toolkit behavior contract finalized:
- architecture/github-pages-static-spa/ci-cd/03-toolkit-spec.md

4. Token schema finalized:
- architecture/github-pages-static-spa/ci-cd/06-template-token-schema.md

5. Token-to-file inventory finalized:
- architecture/github-pages-static-spa/ci-cd/07-template-file-inventory.md

6. Wizard behavior contract finalized:
- architecture/greenfield-wizard-spec.md

## Decision Gate Questions
1. Project type support for v1 wizard is confirmed as github-pages-static-spa only.
2. Profile combinations for v1 are confirmed.
3. Required vs optional wizard prompts are confirmed.
4. Default values for core tokens are confirmed.
5. Secret-name handling policy (names only, no values) is confirmed.
6. Dry-run and WhatIf behavior is confirmed.
7. Overwrite/merge strategy is confirmed.

## Implementation Readiness Checks
1. For v1 scope, open decisions are either resolved or explicitly deferred with owner and follow-up date.
2. Every token in 06-template-token-schema.md appears in 07-template-file-inventory.md mapping.
3. Every required profile has at least one end-to-end playbook path in 04-adoption-playbooks.md.
4. Validation and operations checks are aligned with toolkit behavior.
5. Current-asset appendix includes enough baseline detail to derive template files.

## Deliverables For First Implementation Iteration
1. Wizard script skeleton:
- architecture/new-project-wizard.ps1

2. Toolkit script placeholders:
- architecture/github-pages-static-spa/ci-cd/scripts/bootstrap-cicd.ps1
- architecture/github-pages-static-spa/ci-cd/scripts/configure-cicd.ps1
- architecture/github-pages-static-spa/ci-cd/scripts/validate-cicd.ps1

3. Template placeholders:
- architecture/github-pages-static-spa/ci-cd/templates/.github/workflows/deploy-dev-pages.yml
- architecture/github-pages-static-spa/ci-cd/templates/.github/workflows/release.yml
- architecture/github-pages-static-spa/ci-cd/templates/scripts/build.ps1
- architecture/github-pages-static-spa/ci-cd/templates/scripts/dev-publish.ps1
- architecture/github-pages-static-spa/ci-cd/templates/scripts/release.ps1

4. Config artifacts:
- .architecture/project-init.config.json
- .architecture/project-init.report.md

## Out of Scope For First Iteration
1. Multi-project-type wizard support.
2. Fully non-interactive CI bootstrap pipelines.
3. Automatic GitHub secret creation.
4. Advanced merge tooling for user-modified templates.

## Exit Criteria For Planning Phase
1. Checklist items are reviewed and accepted.
2. Any remaining open decisions are explicitly deferred and documented.
3. Implementation start is explicitly approved.
