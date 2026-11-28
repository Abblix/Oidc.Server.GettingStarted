# One image holds the three apps and a certificate of its own for localhost. entrypoint.sh chooses the one they serve:
# the host's development certificate when compose.yaml mounts it, this one otherwise.

FROM mcr.microsoft.com/dotnet/sdk:11.0.100 AS certificates
WORKDIR /certificates

# The ASP.NET Core development certificate for localhost, the one dotnet dev-certs makes on a developer machine,
# written as localhost.crt and localhost.key. It is self-signed, so it is also the root the apps trust with it.
RUN dotnet dev-certs https --export-path /certificates/localhost.crt --format PEM --no-password \
 && chmod 0444 localhost.crt

FROM mcr.microsoft.com/dotnet/sdk:11.0.100 AS build
WORKDIR /src

COPY ProviderApp/ProviderApp.csproj ProviderApp/
COPY McpServerApp/McpServerApp.csproj McpServerApp/
COPY McpClientApp/McpClientApp.csproj McpClientApp/

RUN dotnet restore ProviderApp/ProviderApp.csproj \
 && dotnet restore McpServerApp/McpServerApp.csproj \
 && dotnet restore McpClientApp/McpClientApp.csproj

COPY . .

RUN dotnet publish ProviderApp/ProviderApp.csproj --no-restore -o /app/ProviderApp \
 && dotnet publish McpServerApp/McpServerApp.csproj --no-restore -o /app/McpServerApp \
 && dotnet publish McpClientApp/McpClientApp.csproj --no-restore -o /app/McpClientApp

FROM mcr.microsoft.com/dotnet/aspnet:11.0.0

COPY --from=build /app /app
COPY --from=certificates /certificates/localhost.crt /etc/mcp-sample/image-certificate/localhost.crt
# Readable by the apps' user alone; copied after the certificate, whose copy creates the folder open to all
COPY --from=certificates --chown=app:app --chmod=0400 /certificates/localhost.key /etc/mcp-sample/image-certificate/localhost.key
COPY --chmod=0555 entrypoint.sh /usr/local/bin/mcp-sample-entrypoint

ENV \
    # The public roots, so the provider can fetch an agent's metadata document from its vendor's site; the entrypoint
    # adds the certificate the apps serve, so they can call each other
    SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    # Each service names its own addresses; the image's default http listener on 8080 is not one of them
    ASPNETCORE_HTTP_PORTS=

# A volume mounted here starts with this folder's owner, so the apps' user can write its keys there
RUN mkdir -p /home/app/.aspnet/DataProtection-Keys && chown -R app:app /home/app/.aspnet

USER app
ENTRYPOINT [ "mcp-sample-entrypoint" ]
