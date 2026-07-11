# Template File Inventory and Token Mapping

## Purpose
Map canonical tokens to concrete template target files and replacement intent.

## Current Phase
1. Planning Phase only.
2. No template rendering script is implemented by this document.

## Scope
1. Workflow templates
2. PowerShell script templates
3. VS Code launch template
4. Supporting root files affected by profile setup

## Inventory Format
For each template file:
1. Profile applicability
2. Token usage list
3. Replacement intent notes
4. Validation checks

## Workflow Templates

### .github/workflows/deploy-dev-pages.yml
- Profile applicability:
1. Dual-repo dev deployment
- Tokens:
1. {{DEV_BRANCH}}
2. {{PUBLISH_DIR}}
3. {{DEV_CNAME}}
4. {{DEV_PAGES_TOKEN_SECRET_NAME}}
5. {{DEV_PAGES_REPO_SECRET_NAME}}
6. {{PAGES_PUBLISH_BRANCH}}
- Replacement intent:
1. Trigger branch list should include {{DEV_BRANCH}}.
2. Publish source path should use {{PUBLISH_DIR}}.
3. CNAME writer step should use {{DEV_CNAME}}.
4. Workflow secret references should use configured secret-name tokens.
5. Publish branch target should use {{PAGES_PUBLISH_BRANCH}}.
- Validation checks:
1. No unresolved tokens remain.
2. Trigger branch is not empty.
3. Secret references are syntactically valid GitHub expression syntax.

### .github/workflows/release.yml
- Profile applicability:
1. Tag-driven release
- Tokens:
1. {{RELEASE_NOTES_PATH}}
- Replacement intent:
1. Release body path should use {{RELEASE_NOTES_PATH}}.
- Validation checks:
1. File path exists or is expected to be generated before release.

## PowerShell Script Templates

### dev-publish.ps1
- Profile applicability:
1. Dual-repo dev deployment
2. Optional in single-repo Pages
- Tokens:
1. {{DEV_BRANCH}}
2. {{PUBLISH_DIR}} (if referenced by future script extraction)
- Replacement intent:
1. Required branch default should align to {{DEV_BRANCH}}.
2. Build/deploy source assumptions must align to {{PUBLISH_DIR}}.
- Validation checks:
1. Branch guard value is non-empty.
2. Script still supports WhatIf/dry-run safety model where applicable.

### release.ps1
- Profile applicability:
1. Tag-driven release
- Tokens:
1. {{MAIN_BRANCH}}
2. {{RELEASE_NOTES_PATH}}
- Replacement intent:
1. Main-branch checks align to {{MAIN_BRANCH}}.
2. Release notes path checks align to {{RELEASE_NOTES_PATH}}.
- Validation checks:
1. Branch gating is deterministic.
2. Release notes path is resolvable.

### build.ps1
- Profile applicability:
1. Single-repo Pages
2. Dual-repo dev deployment
3. Tag-driven release
- Tokens:
1. {{PUBLISH_DIR}}
- Replacement intent:
1. Deployment source validation path should align to {{PUBLISH_DIR}}.
- Validation checks:
1. Publish path exists check is deterministic.

## Developer Experience Template

### .vscode/launch.json
- Profile applicability:
1. Optional for local maintainer workflow
- Tokens:
1. {{DEV_BRANCH}} (if args are templated)
- Replacement intent:
1. Dev Publish launch args should align with configured branch value.
- Validation checks:
1. JSON remains valid.
2. Script paths remain workspace-relative and resolvable.

## Root File Side Effects

### docs/CNAME
- Profile applicability:
1. Dev dual-repo workflow output step
2. Production Pages deployment profile
- Tokens:
1. {{DEV_CNAME}}
2. {{PROD_CNAME}}
- Replacement intent:
1. Dev workflow writes {{DEV_CNAME}} during dev deploy.
2. Production workflow or release process writes {{PROD_CNAME}} when applicable.
- Validation checks:
1. CNAME values are valid hostnames.

## Token-to-File Matrix
| Token | Primary Files | Profiles |
|---|---|---|
| {{PROJECT_NAME}} | metadata/config files | all |
| {{SOURCE_REPO}} | metadata/config files | all |
| {{MAIN_BRANCH}} | release.ps1 | tag-driven release |
| {{DEV_BRANCH}} | deploy-dev-pages.yml, dev-publish.ps1, launch.json | dual-repo dev |
| {{DEV_CNAME}} | deploy-dev-pages.yml, docs/CNAME | dual-repo dev |
| {{PROD_CNAME}} | production CNAME process | single-repo, release |
| {{DEV_PAGES_REPO}} | config, workflow external repo reference source | dual-repo dev |
| {{DEV_PAGES_TOKEN_SECRET_NAME}} | deploy-dev-pages.yml | dual-repo dev |
| {{DEV_PAGES_REPO_SECRET_NAME}} | deploy-dev-pages.yml | dual-repo dev |
| {{RELEASE_NOTES_PATH}} | release.yml, release.ps1 | tag-driven release |
| {{PUBLISH_DIR}} | deploy-dev-pages.yml, build.ps1 | all |
| {{PAGES_PUBLISH_BRANCH}} | deploy-dev-pages.yml | single-repo or dual-repo |

## Replacement Order
1. Render config values.
2. Replace workflow tokens.
3. Replace script tokens.
4. Replace optional developer-experience files.
5. Run unresolved-token validation.
6. Run profile-specific validation checks.

## Open Decisions
1. Whether to template launch.json by default or keep it optional.
2. Whether release.ps1 should expose release notes path as first-class script parameter.
3. Whether production CNAME writing is workflow-driven or release-script-driven by default.
