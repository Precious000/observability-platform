# Runbook: SLO Slow Burn

## What is this alert?
The service is consuming its error budget at 5x the normal rate. At this pace 5% of the monthly error budget will be consumed in 6 hours.

## Likely causes
- Gradual degradation in service quality
- Increasing latency from a growing database or cache miss rate
- Background noise from non-critical errors accumulating

## First 3 investigation steps
1. Check the error rate trend in the SLO dashboard — is it stable or climbing?
2. Check latency percentiles — is P99 degrading while P50 stays healthy?
3. Review logs in Loki for recurring error patterns over the last hour

## Resolution
- Identify and fix root cause before it escalates to fast burn
- If latency related: check service response times and dependencies

## Should I roll back?
Only roll back if a deployment is clearly correlated. Otherwise investigate root cause first.

## Escalation
Assign to an engineer within the hour. Does not require immediate page but needs attention today.
