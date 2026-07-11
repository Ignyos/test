# Appendix: Current KAP CI/CD Assets

## Purpose
Preserve exact asset paths and observed behavior as reference inputs for reusable templates.

## Current Phase
1. Planning Phase reference appendix.
2. Content is snapshot-oriented and should be refreshed when source workflows/scripts change materially.

## Repository Assets
1. Workflow: .github/workflows/deploy-dev-pages.yml
- Trigger: push to dev, workflow_dispatch
- Publish action: peaceiris/actions-gh-pages@v4
- Publish source: ./docs
- External target repo: from DEV_PAGES_REPO secret
- Token: DEV_PAGES_TOKEN secret
- CNAME write step: docs/CNAME set to kap-dev.ignyos.com

2. Workflow: .github/workflows/release.yml
- Trigger: push tags
- Action: softprops/action-gh-release@v1
- Release body source: RELEASE_NOTES.md

3. Script: build.ps1
- Validates docs directory exists for deploy source.

4. Script: dev-publish.ps1
- Default branch requirement: dev
- Build invocation before commit/push unless SkipBuild
- Asset version stamp update in index.html references
- Service worker cache name stamp update
- Commit and push behavior

5. Script: release.ps1
- Main-branch release orientation
- Non-main test mode behavior
- Diff artifact generation in release folder
- Clipboard prompt generation for release notes workflow
- Commit/tag/push flow

6. VS Code launch profile file: .vscode/launch.json
- Includes Clean, Release, Dev Publish profiles

## Notes for Template Extraction
1. Replace hardcoded domains and secret names with tokens.
2. Keep workflow semantics unchanged unless profile configuration requires adjustment.
3. Preserve release flow behavior while allowing optional prompt customization.
