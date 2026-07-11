# Release v2026-07-11-19-25

## Overview
This release configures the custom domain for the published site so the deployment resolves to the intended hostname.

## New Features
- **Custom Domain Setup**: Adds a GitHub Pages CNAME configuration for test.ignyos.com so the site can serve from the configured domain.

## Improvements
- **Publish Configuration**: Improves deployment readiness by including domain mapping in the docs publish output.

## Bug Fixes
- **None**: No bug fixes are included in this release.

## Technical Changes
- Adds docs/CNAME with test.ignyos.com.

## Installation
- Pull the latest changes and publish the docs output as usual.

## Requirements
- DNS for test.ignyos.com must point to the GitHub Pages target for this site.

## Documentation
- See repository deployment documentation and README for publishing workflow details.

