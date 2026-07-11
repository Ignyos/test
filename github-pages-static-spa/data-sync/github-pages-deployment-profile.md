# GitHub Pages Deployment Profile (Static SPA)

## Purpose
Define deployment and runtime constraints for using the sync architecture in GitHub Pages-hosted static SPA applications.

## Current Phase
1. Planning Phase only.
2. No code changes required by this document.

## Hosting Constraints
1. App is hosted as static assets only.
2. No server-side token exchange is available by default.
3. OAuth flows must be browser-compatible for public client usage.
4. Route fallback behavior must support SPA deep links.

## Origin and Path Model
1. Supported deployment origins include custom domain and github.io domain.
2. OAuth redirect URIs must match exact deployed origin and path.
3. Environment separation (dev/prod) must use distinct origin or path scopes.
4. Sync data scope keys must include environment value.

## OAuth and Identity Requirements
1. Use browser-safe OAuth configuration for static public clients.
2. Configure allowed JavaScript origins for each deployment origin.
3. Configure redirect URIs for each deployment origin/path pair.
4. Block startup sync when identity SDK is unavailable or misconfigured.
5. Surface actionable blocked reason when auth prerequisites are not met.

## CSP and External Script Requirements
1. Permit identity SDK source domains in CSP/script policy.
2. Detect blocked identity SDK load and map to blocked state reason.
3. Avoid silent failures when script blockers are present.

## Service Worker and Cache Behavior
1. Service worker updates must not preserve stale sync core assets after publish.
2. Cache/version strategy must align app shell and sync scripts in one release unit.
3. On detected version drift, prompt refresh before user initiates sync.
4. Lock and revision logic must not rely on service worker background execution.

## Runtime Availability Rules
1. Sync operations are foreground and user-initiated for free tier profile.
2. Offline state must map to blocked reason with clear retry guidance.
3. Pending local changes state persists across reloads and restarts.

## Security and Privacy Baseline
1. Never store OAuth access tokens in logs or exported diagnostics.
2. Diagnostics identifiers must be non-sensitive and scoped for troubleshooting only.
3. User-facing diagnostics should avoid exposing provider internal identifiers unless support mode is enabled.

## User Experience Requirements (Deployment Profile)
1. Show progress indicator during each user-initiated sync run.
2. Show terminal outcome confirmation for each run.
3. Show explicit blocked reason and recovery action for auth/network/lock contention.
4. Display last successful sync timestamp and last outcome.

## Release and Rollout Checklist
1. Verify OAuth origin and redirect URI configuration.
2. Verify identity SDK loading from deployed origin.
3. Verify service worker cache name/version stamp update.
4. Verify Sync Now end-to-end behavior on two devices.
5. Verify blocked reason messages for offline/auth/lock contention.

## Open Decisions
1. Whether support-mode diagnostics are hidden behind a user toggle.
2. Whether multi-origin deployments require explicit tenant/environment labeling in UI.
