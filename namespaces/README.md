# Namespace request: order-service

order-service deploys into the platform-provisioned `decomposition-dev` and
`decomposition-staging` namespaces (see `docs/decomposition-plan.md`). Namespaces are
owned by the platform team and provisioned through the `K8sNamespaces` CDK construct in
`platform-engineering-shared-services`.

## Request

Add (or keep) these entries in the `namespaces` array of `cdk/bin/cdk.ts`:

| Stack | Entry |
|-------|-------|
| `WorkshopPlatformDev` | `{ name: 'decomposition-dev', environment: 'dev', team: 'dotnet-angular-monolith' }` |
| `WorkshopPlatformDev` / `WorkshopPlatformStaging` | `{ name: 'decomposition-staging', environment: 'staging', team: 'dotnet-angular-monolith' }` |

Both entries already exist, so the default quota (`requests.cpu: 2`, `requests.memory: 4Gi`,
`limits.cpu: 4`, `limits.memory: 8Gi`, `pods: 20`) applies. order-service needs no
override: it uses one pod per environment (dev 50m/128Mi requests, staging 100m/256Mi
requests plus one 1Gi `gp2` PVC).

Two gaps between the platform docs and the CDK construct are requested here as well:

- `K8sNamespaces` creates no NetworkPolicies, although `docs/onboarding.md` says each
  namespace gets the `k8s/network-policies/default-deny.yaml` baseline.
- `K8sNamespaces` sets no `services`/`persistentvolumeclaims` quota and no LimitRange
  `max`, which `k8s/resource-quotas/standard.yaml` defines.

## Manifests

`decomposition-dev/` and `decomposition-staging/` hold what the namespace must contain:
the Namespace with the platform labels, `<ns>-quota`, `<ns>-limits`, and the four baseline
NetworkPolicies. Until the construct applies the policies, the platform team (or a local
kind cluster) applies them with:

```bash
kubectl apply -k namespaces/decomposition-dev
kubectl apply -k namespaces/decomposition-staging
```
