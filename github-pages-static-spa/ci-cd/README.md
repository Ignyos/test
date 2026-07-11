# Static SPA CI/CD Reuse Pack

## Purpose
- Document a reusable CI/CD approach for GitHub Pages static SPA projects.
- Preserve current KAP workflow behavior as reference.
- Define a configurable PowerShell toolkit model for adoption in existing and greenfield projects.

## Current Phase
1. Planning and v1 implementation.
2. Initial script/tool/template set is implemented under architecture/new-project-wizard.ps1 and architecture/github-pages-static-spa/ci-cd/scripts plus architecture/github-pages-static-spa/ci-cd/templates.
3. This documentation set still includes planning sections and open decisions for next iterations.

## Documentation Map
1. Current state inventory: architecture/github-pages-static-spa/ci-cd/00-current-state-inventory.md
2. CI/CD profiles and architecture: architecture/github-pages-static-spa/ci-cd/01-cicd-profiles.md
3. GitHub setup checklist: architecture/github-pages-static-spa/ci-cd/02-github-setup-checklist.md
4. PowerShell toolkit specification: architecture/github-pages-static-spa/ci-cd/03-toolkit-spec.md
5. Adoption playbooks: architecture/github-pages-static-spa/ci-cd/04-adoption-playbooks.md
6. Validation and operations runbook: architecture/github-pages-static-spa/ci-cd/05-validation-and-operations.md
7. Template token schema: architecture/github-pages-static-spa/ci-cd/06-template-token-schema.md
8. Template file inventory and token mapping: architecture/github-pages-static-spa/ci-cd/07-template-file-inventory.md
9. Implementation kickoff checklist: architecture/github-pages-static-spa/ci-cd/08-implementation-kickoff-checklist.md
10. Current assets appendix: architecture/github-pages-static-spa/ci-cd/appendix-current-assets.md
11. Greenfield wizard specification: architecture/greenfield-wizard-spec.md

## Design Direction (Current)
1. Use a template-first reusable model.
2. Keep exact current workflow/script behavior in appendix snapshots.
3. Support two deployment profiles:
- Dual-repo dev deployment on dev-branch push
- Tag-driven production release

## Cross-References
1. Data sync architecture set: architecture/github-pages-static-spa/data-sync/README.md
2. Free tier planning docs: requirements/google-drive-sync-free-tier-v2/01-design-spec.md
