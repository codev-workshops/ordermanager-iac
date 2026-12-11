# app_dotnet-angular-monolith-iac
Service-specific IaC for the OrderManager monolith. Helm charts, Dockerfile, ArgoCD manifests, CI/CD pipeline conforming to platform-engineering-shared-services standard.

## order-service

The Orders module of the monolith, packaged as its own deployable (API only, no SPA).

| Path | Purpose |
|------|---------|
| `docker/order-service.Dockerfile` | Multi-stage .NET 8 Alpine build; run with the monolith repo root as build context |
| `helm/order-service/` | Helm chart (`values-dev.yaml`, `values-staging.yaml` overlays) |
| `argocd/order-service-{dev,staging}.yaml` | ArgoCD Applications targeting `decomposition-dev` / `decomposition-staging` |
| `ci/order-service-build-push.yaml` | Test, build, smoke-test, push to ECR `workshop/order-service`, open an `image.tag` bump PR |
| `namespaces/` | Namespace request: quota, LimitRange and NetworkPolicy baseline |

The monolith triggers a build with a `repository_dispatch` event of type `ordermanager-monolith-updated` (optional `client_payload.ref`).
