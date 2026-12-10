# app_dotnet-angular-monolith-iac
Service-specific IaC for the OrderManager monolith. Helm charts, Dockerfile, ArgoCD manifests, CI/CD pipeline conforming to platform-engineering-shared-services standard.

ArgoCD applies the chart in sync waves (ConfigMap → Deployment → Service/NetworkPolicy/ServiceMonitor → Ingress → HPA), set per kind by `syncWave` in `helm/ordermanager/values.yaml`. See [docs/decomposition-plan.md](docs/decomposition-plan.md#argo-cd-sync-waves) for the convention extracted services follow.
