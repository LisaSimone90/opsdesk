# Day 8 Architecture Practice: Promotion Rules & Schema Compatibility

## Promotion Rule (10% Canary -> 100%)
Promote only when all of the following hold on the canary revision:
1. Errors: 0% reproducible 5xx errors on critical routes (/healthz, /readyz, /version, /secure) across the canary sample.
2. Response Time: Canary p95 latency stays within the baseline revision's acceptable threshold (no sustained regression).
3. Database-Schema Compatibility: Any schema change deployed with the canary must be backward-compatible with the previous revision (expand-first/additive) so rolling traffic back to the old revision does not break queries or writes.

## Old App Revision vs. New Database Column
- Safe Rollback: Old revision (r002) reads/writes a table with a new nullable or defaulted column -> OK.
- Broken Rollback: Old revision (r002) inserts into a table with a new NOT NULL column that has no default -> FAILS.

Traffic rollback reverts application code only—not database schema changes. New columns must be nullable or have a safe default until the old revision is fully retired.
