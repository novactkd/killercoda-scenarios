## Step 4: Resolve Secret Key Mismatch and ReadinessProbe Endpoint Failures

Finally, inspect `deployment/checkout-api` and `svc/checkout-api-svc` in **`payments-prod`**. The pod refuses to start, and `checkout-api-svc` has no endpoints.

### Your Objectives

1. **Fix `CreateContainerConfigError` on `checkout-api`:**
   - Inspect `kubectl -n payments-prod describe pod -l app=checkout-api` and `kubectl -n payments-prod get secret payments-db-secret -o yaml`.
   - Notice `checkout-api` looks for Secret key `DB_PASSWORD`, whereas `payments-db-secret` defines lowercase `db_password`. Update `checkout-api` to reference key `db_password`.
2. **Fix the Failing `readinessProbe` (`0/1 Running`):**
   - Once the container starts, observe that the pod stays `0/1 Running` and `endpoints/checkout-api-svc` remains `<none>`.
   - Inspect the `readinessProbe` in `deployment/checkout-api`: it probes HTTP `/healthz` on port `8080`, whereas `nginx:alpine` listens on port `80` and serves `/` (`200 OK`).
   - Update `readinessProbe.httpGet` on `deployment/checkout-api` to `path: /` and `port: 80`.

### Verification Criteria

- `deployment/checkout-api` in `payments-prod` is `1/1` Available (`READY 1/1`).
- `endpoints/checkout-api-svc` in `payments-prod` lists the `checkout-api` Pod IP on port `:80`.

### Helpful Commands

- `kubectl -n payments-prod get deploy,pod,ep,secret`
- `kubectl -n payments-prod describe pod -l app=checkout-api`
- `kubectl -n payments-prod edit deploy checkout-api`
