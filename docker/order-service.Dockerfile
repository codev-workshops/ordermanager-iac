# syntax=docker/dockerfile:1
#
# order-service: the Orders module of the OrderManager monolith, packaged as an
# API-only image (no Angular SPA). Build context is the ordermanager-monolith
# repository root:
#   docker build -f <iac>/docker/order-service.Dockerfile -t order-service <monolith>

ARG DOTNET_VERSION=8.0

# Stage 1: restore (cached until the csproj changes)
FROM mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION}-alpine AS restore
WORKDIR /src
COPY src/OrderManager.Api/OrderManager.Api.csproj src/OrderManager.Api/
RUN --mount=type=cache,id=nuget,target=/root/.nuget/packages \
    dotnet restore src/OrderManager.Api/OrderManager.Api.csproj

# Stage 2: publish (framework-dependent, no apphost, no SPA build)
FROM restore AS publish
COPY src/OrderManager.Api/ src/OrderManager.Api/
RUN --mount=type=cache,id=nuget,target=/root/.nuget/packages \
    dotnet publish src/OrderManager.Api/OrderManager.Api.csproj \
      --configuration Release \
      --no-restore \
      --output /app/publish \
      -p:UseAppHost=false \
      -p:DebugType=None \
      -p:GenerateDocumentationFile=false

# Stage 3: runtime (ASP.NET Core 8 on Alpine, non-root)
FROM mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION}-alpine AS runtime
ARG VERSION=dev
ARG REVISION=unknown
LABEL org.opencontainers.image.title="order-service" \
      org.opencontainers.image.description="OrderManager Orders module" \
      org.opencontainers.image.source="https://github.com/codev-workshops/ordermanager-monolith" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}"

ENV ASPNETCORE_HTTP_PORTS=8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    DOTNET_RUNNING_IN_CONTAINER=true \
    DOTNET_gcServer=0 \
    DOTNET_EnableDiagnostics=0 \
    ConnectionStrings__DefaultConnection="Data Source=/data/orders.db"

WORKDIR /app
RUN mkdir -p /data && chown "$APP_UID" /data
COPY --from=publish --chown=root:root /app/publish .

USER $APP_UID
EXPOSE 8080
VOLUME ["/data"]
ENTRYPOINT ["dotnet", "OrderManager.Api.dll"]
