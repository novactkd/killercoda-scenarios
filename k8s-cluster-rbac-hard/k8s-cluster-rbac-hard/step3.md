## Step 3: Fix Broken RBAC `Role` and `RoleBinding` Permissions

The CI/CD pipeline authenticates as `ServiceAccount` **`deploy-bot`** in namespace **`payments-prod`** to manage `deployments` and `pods`, but all API calls are currently rejected with `Forbidden`.

### Your Objectives

1. **Verify Current Permissions with `kubectl auth can-i`:**
   - Test what `system:serviceaccount:payments-prod:deploy-bot` can currently do in `payments-prod`:
     - `kubectl auth can-i create deployments --as=system:serviceaccount:payments-prod:deploy-bot -n payments-prod`
     - `kubectl auth can-i delete pods --as=system:serviceaccount:payments-prod:deploy-bot -n payments-prod`
2. **Inspect and Fix `Role/deploy-manager` in `payments-prod`:**
   - Inspect `kubectl -n payments-prod get role deploy-manager -o yaml`.
   - Grant `["get", "list", "watch", "create", "update", "patch", "delete"]` on:
     - `resources: ["pods"]` in `apiGroups: [""]`
     - `resources: ["deployments"]` in `apiGroups: ["apps"]`
3. **Inspect and Fix `RoleBinding/deploy-bot-rb` in `payments-prod`:**
   - Inspect `kubectl -n payments-prod get rolebinding deploy-bot-rb -o yaml`.
   - Notice `subjects[0].kind` is mistakenly set to `User` without a `namespace`. Update it to `kind: ServiceAccount`, `name: deploy-bot`, `namespace: payments-prod` (and remove `apiGroup: rbac.authorization.k8s.io` from the subject entry).

### Verification Criteria

- `kubectl auth can-i create deployments --as=system:serviceaccount:payments-prod:deploy-bot -n payments-prod` outputs `yes`.
- `kubectl auth can-i delete deployments --as=system:serviceaccount:payments-prod:deploy-bot -n payments-prod` outputs `yes`.
- `kubectl auth can-i delete pods --as=system:serviceaccount:payments-prod:deploy-bot -n payments-prod` outputs `yes`.

### Helpful Commands

- `kubectl -n payments-prod get role,rolebinding`
- `kubectl -n payments-prod edit role deploy-manager`
- `kubectl -n payments-prod edit rolebinding deploy-bot-rb`
