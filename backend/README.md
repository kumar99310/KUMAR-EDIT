# KUMAR EDIT Backend Architecture

This folder documents the backend foundation planned for KUMAR EDIT. It is not a running production server yet.

## Architecture
- Flutter app: Android-first client and shared UI.
- API service: authenticated REST endpoints for projects, uploads, render jobs and user settings.
- Database: PostgreSQL for users, projects, jobs, subscriptions and usage records.
- Object storage: S3-compatible storage for uploaded media, generated assets and exports. Do not store permanent media on ephemeral server filesystems.
- Job queue + worker: Redis-backed queue for long-running AI generation and media processing.
- AI provider adapters: server-side adapters for text/image-to-video, speech, captions and image generation. Providers are selected/configured by the operator.
- Media worker: FFmpeg-based processing for trimming, merging, transcoding, thumbnails, audio mix and export. Validate platform licensing and codec support before release.
- Observability: structured logs, crash/error reporting, metrics, rate limits and audit events.

## Security requirements
1. Keep all provider API keys on the server, never in Flutter assets, source code or public GitHub files.
2. Use environment variables or a managed secrets store in deployment.
3. Authenticate users; authorize every project/media operation by owner.
4. Use short-lived signed upload/download URLs.
5. Validate file type, size, duration and media metadata; scan uploads where supported.
6. Apply per-user quotas, request limits, job limits and cost controls.
7. Encrypt traffic with HTTPS and encrypt stored data at rest.
8. Never log passwords, access tokens, API keys or signed URLs.
9. Add account deletion/export and privacy policy flows before public launch.
10. Test backups, restore, abuse controls and provider failure handling.

## Provider integration policy
No provider is enabled by this blueprint. Choose services based on availability, region, pricing, output rights, commercial-use terms, rate limits and data handling. Keep provider-specific code behind adapters so services can be changed without changing the Flutter UI.

## Planned API groups
- POST /v1/auth/* - authentication integration
- GET/POST /v1/projects - project metadata
- POST /v1/uploads/presign - secure media upload URL
- POST /v1/render-jobs - enqueue generation/render task
- GET /v1/render-jobs/:id - status and progress
- POST /v1/render-jobs/:id/cancel - cancel supported jobs
- GET /v1/assets/:id/download - authorised export download
- GET/PUT /v1/me/settings - user preferences

All endpoints require authentication except health checks and explicitly public metadata. Add request schemas and versioned API documentation before implementation.

## Deployment target
Use a managed container host for the API and workers, managed PostgreSQL, Redis, and durable object storage. Configure staging and production separately. The Flutter app should call only the HTTPS API base URL; it must never call AI provider APIs with secret credentials directly.

## Build sequence
1. Implement API skeleton, health check and typed configuration.
2. Add authentication and PostgreSQL schema/migrations.
3. Add project CRUD and object-storage upload/download.
4. Add job queue, worker and provider adapters.
5. Add FFmpeg render pipeline and progress reporting.
6. Add billing/usage limits only after provider cost model is selected.
7. Add monitoring, security testing and production deployment.
