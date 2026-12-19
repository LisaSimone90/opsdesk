# Day 8 Evidence — Revisions, Canaries, and Declared Rollback

- Goal: Deploy a new /version endpoint as a named Cloud Run revision, split traffic 90/10 in Terraform, run a 100-request canary check, trigger a deterministic failure on /version, and execute a declared Terraform rollback to 100% healthy traffic.
- Environment: Live cloud (alpine-bond-501500-f8, us-central1, opsdesk-api).
- Baseline Revision: opsdesk-api-00008-lpw
- Canary Revision (Healthy): opsdesk-api-r002 (APP_VERSION=r002)
  - 100-Request Split: 89 requests HTTP 404 (opsdesk-api-00008-lpw), 11 requests HTTP 200 (opsdesk-api-r002).
  - Logs: Verified both revisions serving traffic independently via gcloud logging read.
- Failure Drill (opsdesk-api-r003):
  - Deterministic HTTP 500 on /version only, deployed at 10% traffic (sha256:5dccd58c89567e22f89e73ba461d69c85dcafa72f618b9306b1658e488262955).
  - 30-Request Check: 27 HTTP 404 (baseline), 3 HTTP 500 (opsdesk-api-r003).
  - Lesson: Healthy /healthz does not prove /version works; route-specific validation is required.
- Declared Rollback:
  - Updated terraform/main.tf to route 100% traffic to opsdesk-api-r002 (terraform apply completed in 11s).
  - 20-Request Verification: 20/20 HTTP 200 returning {"service":"opsdesk-api","version":"r002"}.
- Cleanup: Removed simulated r003 failure from app/main.py; left opsdesk-api-r002 at 100% traffic.
