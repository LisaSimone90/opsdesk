# OpsDesk Release & Rollback Policy

## Canary Rollout
- Deploy new Cloud Run revisions with an explicit service-prefixed revision name (e.g., `opsdesk-api-r002`) and an immutable image digest.
- Route 90% traffic to the known-good revision and 10% to the canary revision in Terraform.
- Inspect status codes and Cloud Logging filtered by `resource.labels.revision_name` separately for each revision.

## Rollback Triggers
- Any reproducible failure on a critical route (including `/version`, `/healthz`, `/readyz`, or `/secure`).
- An unacceptable measured 5xx error rate or latency regression on the canary revision.

## Rollback & Reconciliation
- Route 100% traffic back to the known-good revision via Terraform.
- Leave the failed revision/image available only for investigation (0% traffic).
- Any emergency CLI traffic shift must be reconciled back into Terraform and Git immediately so subsequent applies do not undo the fix.
