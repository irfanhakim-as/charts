# [GoToSocial](https://codeberg.org/superseriousbusiness/gotosocial)

Fast, fun, small ActivityPub server.

## Prerequisites

> [!NOTE]  
> You may refer to [Orked](https://github.com/irfanhakim-as/orked) for help with setting up a Kubernetes cluster that meets all the following prerequisites.

- Kubernetes 1.19+
- Helm 3.2.0+
- Longhorn 1.4.1+

---

## Preflight checklist

> [!IMPORTANT]  
> The following items are required to be set up prior to installing this chart.

### Decide on the domain

GoToSocial is served from a single domain that is part of the identity of every account and post. It cannot be changed once the instance has run.

```yaml
gotosocial:
  domain: "social.example.com"
```

To use a shorter domain in account names (e.g. `@user@example.com`), also set `gotosocial.accountDomain` before the first run:

```yaml
gotosocial:
  domain: "social.example.com"
  accountDomain: "example.com"
```

The account domain must then redirect the `/.well-known/webfinger`, `/.well-known/host-meta`, and `/.well-known/nodeinfo` paths to the same paths on `gotosocial.domain`:

- With `httpRoute.enabled`, the chart creates these redirects. The Gateway needs a listener and a certificate for the account domain, and the account domain must resolve to the Gateway. To handle the redirects yourself, set `httpRoute.accountDomainRedirect` to `"false"`.
- Otherwise, set up the redirects on the server that serves the account domain.

Set `ingress.enabled` to expose GoToSocial through an Ingress with a certificate from cert-manager, or `httpRoute.enabled` to expose it through an HTTPRoute attached to a Gateway. Alternatively, expose the `<release name>-gotosocial-svc` Service by other means (e.g. a tunnel) and keep `gotosocial.domain` set to the public domain.

### Decide on the database

GoToSocial supports SQLite and Postgres. Only one GoToSocial instance may use a database at a time.

SQLite is the default and requires persistent storage to keep the database across restarts:

```yaml
db:
  type: "sqlite"
storage:
  data:
    enabled: true
```

**Alternatively**, use an external Postgres database. This chart does not bundle one.

1. Provision a database and user for GoToSocial on your Postgres server.

2. Set the connection details as the `db.*` settings in your installation's values file:

    ```yaml
    db:
      type: "postgres"
      host: "postgres.example.com"
      port: "5432"
      name: "gotosocial"
      user: "gotosocial"
      password: "<password>"
    ```

### Decide on the file storage

Media is stored on the data storage by default, which requires persistent storage:

```yaml
files:
  backend: "local"
storage:
  data:
    enabled: true
```

**Alternatively**, use S3-compatible file storage.

1. Create a bucket and an access key for GoToSocial.

2. Set the connection details as the `s3.*` settings in your installation's values file:

    ```yaml
    files:
      backend: "s3"
    s3:
      endpoint: "s3.example.com"
      bucket: "gotosocial"
      accessKeyId: "<access key>"
      secretAccessKey: "<secret key>"
    ```

    Clients download media directly from the file storage unless `s3.proxy` is set to `"true"`.

---

## Recommended configurations

> [!NOTE]  
> The following configuration recommendations might not be the default settings for this chart but are **highly recommended**. Please carefully consider them before configuring your installation.

### Update strategy

Keep `replicaCount` at `1` and set the update strategy to `Recreate`, so that two Pods never use the same database or storage during an upgrade:

```yaml
updateStrategy:
  type: "Recreate"
```

### Trusting the reverse proxy

GoToSocial applies rate limits by client IP address. Behind an ingress controller or Gateway, set `network.trustProxy` to the IP address or CIDR range of its Pods so the real client IP is used:

```yaml
network:
  trustProxy: "10.42.0.0/16"
```

### Storage for SQLite

Avoid NFS and SMB storage classes for the data storage when using SQLite, as the database may become corrupted on network shares.

### Cache storage

Keep the cache between restarts to shorten the startup time:

```yaml
storage:
  cache:
    enabled: true
```

### Health probes

Enable the startup probe whenever the liveness probe is enabled, so that long database migrations are not interrupted:

```yaml
probes:
  gotosocial:
    startup:
      enabled: true
    liveness:
      enabled: true
    readiness:
      enabled: true
```

### Signing in with OpenID Connect

Register a client on your provider with the redirect URL `https://<domain>/auth/callback`, then set the `oidc.*` settings:

```yaml
oidc:
  enabled: "true"
  idpName: "Example"
  issuer: "https://id.example.com"
  clientId: "<client id>"
  clientSecret: "<client secret>"
```

### Applying rules and policies to specific paths

With `httpRoute.enabled`, use `httpRoute.extraRoutes` to give specific paths their own rules and policies (e.g. to allow the admin API from a local network only):

```yaml
httpRoute:
  enabled: true
  extraRoutes:
    - name: "admin"
      matches:
        - path:
            type: "PathPrefix"
            value: "/api/v1/admin"
      securityPolicy:
        authorization:
          defaultAction: "Deny"
          rules:
            - action: "Allow"
              principal:
                clientCIDRs:
                  - "192.168.0.0/16"
```

The `securityPolicy` and `backendTrafficPolicy` settings require [Envoy Gateway](https://gateway.envoyproxy.io). Every extra route requires a `name` and `matches`. Policies set on `httpRoute` do not apply to extra routes, so repeat any that they also need. Use `httpRoute.extraRules` to add matches and filters to the main HTTPRoute.

### Managing secrets separately

To keep sensitive values out of the values file, set `gotosocial.existingSecret` to the name of a Secret you manage yourself. Its keys must be environment variable names (e.g. the ones listed here), and any key it sets takes precedence over the same setting in the values file:

- `GTS_DB_PASSWORD`
- `GTS_DB_POSTGRES_CONNECTION_STRING`
- `GTS_STORAGE_S3_ACCESS_KEY`
- `GTS_STORAGE_S3_SECRET_KEY`
- `GTS_SMTP_USERNAME`
- `GTS_SMTP_PASSWORD`
- `GTS_OIDC_CLIENT_SECRET`

### Additional settings

Any [GoToSocial setting](https://docs.gotosocial.org/en/latest/configuration/) without a chart value can be set as an environment variable:

```yaml
extraEnv:
  - name: "GTS_CACHE_MEMORY_TARGET"
    value: "200MiB"
```

### Collecting metrics

Set `observability.prometheus.enabled` to expose Prometheus metrics on a dedicated port of the Service. The metrics port is never exposed through the Ingress or HTTPRoute. With the Prometheus Operator installed, also set `observability.prometheus.serviceMonitor.enabled` to create a ServiceMonitor for it.

---

## Application configurations

> [!NOTE]  
> The following configurations are expected or recommended to be set up from within the application after completing the installation.

### Create the admin account

1. Create an account:

    ```sh
    kubectl exec --namespace ${namespace} deploy/${releaseName}-gotosocial -c gotosocial -- /gotosocial/gotosocial admin account create --username ${username} --email ${email} --password '${password}'
    ```

    Replace `${namespace}`, `${releaseName}`, `${username}`, `${email}`, and `${password}` accordingly.

2. Promote the account to admin:

    ```sh
    kubectl exec --namespace ${namespace} deploy/${releaseName}-gotosocial -c gotosocial -- /gotosocial/gotosocial admin account promote --username ${username}
    ```

    Replace `${namespace}`, `${releaseName}`, and `${username}` accordingly.

3. Restart GoToSocial to apply the promotion:

    ```sh
    kubectl rollout restart --namespace ${namespace} deploy/${releaseName}-gotosocial
    ```

    Replace `${namespace}` and `${releaseName}` accordingly.

---

## How to add the chart repo

1. Add the repo to your local helm client:

    ```sh
    helm repo add moekai https://charts.moekai.com
    ```

2. Update the repo to retrieve the latest versions of the packages:

    ```sh
    helm repo update
    ```

---

## How to install or upgrade a chart release

1. Get the values file of the GoToSocial chart or an existing installation (release).

    Get the latest GoToSocial chart values file for a new installation:

    ```sh
    helm show values moekai/gotosocial > values.yaml
    ```

    **Alternatively**, get the values file of an existing GoToSocial release:

    ```sh
    helm get values ${releaseName} --namespace ${namespace} > values.yaml
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Edit your GoToSocial values file with the intended configurations:

    ```sh
    nano values.yaml
    ```

    Pay extra attention to the descriptions and sample values provided in the chart values file.

3. Install a new release for GoToSocial or upgrade an existing GoToSocial release:

    ```sh
    helm upgrade --install ${releaseName} moekai/gotosocial --namespace ${namespace} --create-namespace --values values.yaml --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

4. Verify that your GoToSocial release has been installed:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return the release information if the release has been installed.

---

## How to uninstall a chart release

> [!CAUTION]  
> Uninstalling a release will irreversibly delete all the resources associated with the release, including any persistent data.

1. Uninstall the desired release:

    ```sh
    helm uninstall ${releaseName} --namespace ${namespace} --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Verify that the release has been uninstalled:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return nothing if the release has been uninstalled.

---

## Chart configurations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| accounts.allowCustomCss | string | `""` | Specifies whether accounts may set custom CSS for their profile and posts. |
| accounts.customCssLength | string | `""` | The number of characters allowed in custom CSS. |
| accounts.maxProfileFields | string | `""` | The number of profile fields allowed per account. |
| accounts.reasonRequired | string | `""` | Specifies whether sign-up requests must include a reason. |
| accounts.registrationBacklogLimit | string | `""` | The number of sign-ups that may await approval at once. |
| accounts.registrationDailyLimit | string | `""` | The number of approved sign-ups allowed per day. |
| accounts.registrationOpen | string | `""` | Specifies whether anyone may request an account through the sign-up page. |
| affinity | object | `{}` | The scheduling constraints applied to GoToSocial pods. |
| containerSecurityContext | object | `{}` | Security context applied at the GoToSocial container level. |
| db.connectionString | string | `""` | The full PostgreSQL connection string. |
| db.host | string | `""` | The hostname or IP address of the GoToSocial database server. |
| db.maxOpenConnsMultiplier | string | `""` | The number of open database connections allowed per CPU. |
| db.name | string | `""` | The name of the database being used by GoToSocial. |
| db.password | string | `""` | The password associated with the GoToSocial database user. |
| db.port | string | `""` | The port number the GoToSocial database server is listening for connections. Default: `"5432"`. |
| db.sqliteBusyTimeout | string | `""` | The time SQLite waits on a locked database. |
| db.sqliteCacheSize | string | `""` | The size of the SQLite page cache. |
| db.sqliteJournalMode | string | `""` | The SQLite journal mode. |
| db.sqlitePath | string | `""` | The path of the SQLite database file. Default: `"${.storage.data.mountPath}/sqlite.db"`. |
| db.sqliteSynchronous | string | `""` | The SQLite synchronous mode. |
| db.sslCaCert | string | `""` | The PEM CA certificate used to verify the database server. |
| db.sslMode | string | `""` | Specifies whether to use a secure TLS connection when connecting to the database. |
| db.type | string | `""` | The database engine or backend being used by GoToSocial. Default: `"sqlite"`. |
| db.user | string | `""` | The username or user account for accessing the GoToSocial database. |
| extraEnv | list | `[]` | Additional environment variables to be set on the GoToSocial container. |
| extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the GoToSocial container. |
| extraVolumes | list | `[]` | Additional volumes to be added to GoToSocial pods. |
| files.backend | string | `""` | The backend where uploads are stored. Default: `"local"`. |
| files.uploadPath | string | `""` | The uploads directory for the local backend. Default: `"${.storage.data.mountPath}"`. |
| gotosocial.accountDomain | string | `""` | The domain used in account names. Default: `"${.domain}"`. |
| gotosocial.applicationName | string | `""` | The name of the application used in various places. |
| gotosocial.domain | string | `""` | The domain name that GoToSocial is served from. |
| gotosocial.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| gotosocial.initScript | string | `""` | Custom init script to run before the GoToSocial container starts. |
| gotosocial.landingPageUser | string | `""` | The username of the account shown on the landing page of the instance. |
| gotosocial.protocol | string | `""` | The protocol of the public URL of GoToSocial. |
| gotosocial.timezone | string | `""` | The timezone used by GoToSocial for time-based operations. |
| httpRoute.accountDomainRedirect | string | `""` | Specifies whether to redirect account discovery requests from the account domain to the domain. Default: `"true"`. |
| httpRoute.annotations | object | `{}` | Annotations to be applied to every HTTPRoute. |
| httpRoute.backendTrafficPolicy | object | `{}` | Additional BackendTrafficPolicy spec to be applied to the HTTPRoute. |
| httpRoute.enabled | bool | `false` | Specifies whether HTTPRoute should be enabled for hosting GoToSocial services. |
| httpRoute.extraHostnames | list | `[]` | Additional hostnames served by every HTTPRoute. |
| httpRoute.extraRoutes | list | `[]` | Additional HTTPRoutes with their own rules and policies. |
| httpRoute.extraRules | list | `[]` | Additional rules to be added to the main HTTPRoute. |
| httpRoute.gatewayName | string | `""` | The name of the Gateway that the HTTPRoute is attached to. Default: `"envoy-gateway"`. |
| httpRoute.gatewayNamespace | string | `""` | The namespace of the Gateway that the HTTPRoute is attached to. Default: `"envoy-gateway-system"`. |
| httpRoute.sectionName | string | `""` | The name of the Gateway listener that the HTTPRoute is attached to. |
| httpRoute.securityPolicy | object | `{}` | Additional SecurityPolicy spec to be applied to the HTTPRoute. |
| image.gotosocial.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the GoToSocial container image. Default: `"IfNotPresent"`. |
| image.gotosocial.registry | string | `""` | The registry where the GoToSocial container image is hosted. Default: `"docker.io"`. |
| image.gotosocial.repository | string | `""` | The name of the repository that contains the GoToSocial container image used. Default: `"superseriousbusiness/gotosocial"`. |
| image.gotosocial.tag | string | `""` | The tag that specifies the version of the GoToSocial container image used. Default: `Chart appVersion`. |
| image.init.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Init container image. Default: `"IfNotPresent"`. |
| image.init.registry | string | `""` | The registry where the Init container image is hosted. Default: `"docker.io"`. |
| image.init.repository | string | `""` | The name of the repository that contains the Init container image used. Default: `"busybox"`. |
| image.init.tag | string | `""` | The tag that specifies the version of the Init container image used. Default: `"1.36.1"`. |
| imagePullSecrets | list | `[]` | Credentials used to securely authenticate and authorise the pulling of container images from private registries. |
| ingress.className | string | `""` | The class of the ingress controller that handles the Ingress. Default: `"nginx"`. |
| ingress.clusterIssuer | string | `""` | The name of the cluster issuer for Ingress. Default: `"letsencrypt-dns-prod"`. |
| ingress.customAnnotations | list | `[]` | Additional configuration annotations to be added to the Ingress resource. |
| ingress.enabled | bool | `false` | Specifies whether Ingress should be enabled for hosting GoToSocial services. |
| ingress.tlsSecretName | string | `""` | The name of the Secret that stores the TLS certificate of the Ingress. Default: `"${.Release.Name}-gotosocial-tls-cert"`. |
| instance.allowBackdatingStatuses | string | `""` | Specifies whether accounts may create posts dated in the past. |
| instance.deliverToSharedInboxes | string | `""` | Specifies whether to deliver messages to the shared inbox of a server. |
| instance.directoryMode | string | `""` | The visibility of the profile directory. |
| instance.expose.allowlist | string | `""` | Specifies whether to expose the allowed domains through the API. |
| instance.expose.allowlistWeb | string | `""` | Specifies whether to expose the allowed domains on the web page. |
| instance.expose.blocklist | string | `""` | Specifies whether to expose the blocked domains through the API. |
| instance.expose.blocklistWeb | string | `""` | Specifies whether to expose the blocked domains on the web page. |
| instance.expose.customEmojis | string | `""` | Specifies whether to expose the custom emojis of the instance. |
| instance.expose.peers | string | `""` | Specifies whether to expose the list of known servers. |
| instance.expose.publicTimeline | string | `""` | Specifies whether to expose the public timeline. |
| instance.federationMode | string | `""` | The way the instance decides which servers to federate with. |
| instance.federationSpamFilter | string | `""` | Specifies whether to filter incoming messages that look like spam. |
| instance.injectMastodonVersion | string | `""` | Specifies whether to report a Mastodon compatible version to clients. |
| instance.languages | string | `""` | The preferred languages of the instance, as comma-separated BCP47 tags. |
| instance.robotsAllowIndexing | string | `""` | Specifies whether search engines may index the instance. |
| instance.senderMultiplier | string | `""` | The number of delivery workers per CPU. |
| instance.statsMode | string | `""` | The way instance statistics are served. |
| instance.subscriptionsProcessCron | string | `""` | The cron schedule for processing domain permission subscriptions. |
| logging.clientIp | string | `""` | Specifies whether to include the client IP address in logs. |
| logging.dbQueries | string | `""` | Specifies whether to log all database queries. |
| logging.format | string | `""` | The output format of the logs. |
| logging.level | string | `""` | The minimum severity of the logs written by GoToSocial. |
| logging.syslog.address | string | `""` | The address and port of the syslog server. |
| logging.syslog.enabled | string | `""` | Specifies whether to mirror logs to syslog. |
| logging.syslog.protocol | string | `""` | The protocol used to send logs to syslog. |
| logging.timestampFormat | string | `""` | The format of log timestamps as a Go time layout. |
| mail.discloseRecipients | string | `""` | Specifies whether recipients of the same email may see each other. |
| mail.from | string | `""` | The sender address of sent emails. |
| mail.fromDisplayName | string | `""` | The sender name of sent emails. |
| mail.smtp.host | string | `""` | The hostname or IP address of the SMTP server for sending emails. |
| mail.smtp.password | string | `""` | The password for authenticating with the SMTP server. |
| mail.smtp.port | string | `""` | The port number on the SMTP server used for sending emails. |
| mail.smtp.user | string | `""` | The username for authenticating with the SMTP server. |
| media.cleanupCron | string | `""` | The cron schedule for cleaning up media. |
| media.descriptionMaxChars | string | `""` | The maximum number of characters allowed in a media description. |
| media.descriptionMinChars | string | `""` | The minimum number of characters required in a media description. |
| media.emojiLocalMaxSize | string | `""` | The maximum size of custom emojis uploaded to the instance. |
| media.emojiRemoteMaxSize | string | `""` | The maximum size of custom emojis downloaded from other servers. |
| media.ffmpegPoolSize | string | `""` | The number of ffmpeg instances used to process media. |
| media.imageSizeHint | string | `""` | The maximum image size advertised to clients. |
| media.localMaxSize | string | `""` | The maximum size of media uploaded to the instance. |
| media.remoteCacheDuration | string | `""` | The time media from other servers stays cached. |
| media.remoteMaxSize | string | `""` | The maximum size of media downloaded from other servers. |
| media.thumbMaxPixels | string | `""` | The maximum width or height of thumbnails in pixels. |
| media.videoSizeHint | string | `""` | The maximum video size advertised to clients. |
| network.host | string | `""` | The address GoToSocial listens on. |
| network.port | string | `""` | The port GoToSocial listens on. Default: `"8080"`. |
| network.requestIdHeader | string | `""` | The header the request ID is read from. |
| network.trustProxy | string | `""` | The reverse proxies to take the client IP from, as comma-separated IP addresses or CIDR ranges. |
| nodeSelector | object | `{}` | The node labels a node must have for GoToSocial pods to be scheduled onto it. |
| observability.otlpEndpoint | string | `""` | The endpoint of the OTLP collector that receives exported telemetry. |
| observability.prometheus.enabled | bool | `false` | Specifies whether to expose Prometheus metrics on a dedicated container and service port. |
| observability.prometheus.port | string | `""` | The port Prometheus metrics are served on. Default: `"9464"`. |
| observability.prometheus.serviceMonitor.enabled | bool | `false` | Specifies whether to create a ServiceMonitor for scraping GoToSocial metrics. |
| observability.prometheus.serviceMonitor.interval | string | `""` | The interval at which metrics are scraped. Default: `"30s"`. |
| observability.prometheus.serviceMonitor.labels | object | `{}` | Additional labels to be added to the ServiceMonitor. |
| observability.prometheus.serviceMonitor.namespace | string | `""` | The namespace to create the ServiceMonitor in. Default: `"${.Release.Namespace}"`. |
| observability.prometheus.serviceMonitor.scrapeTimeout | string | `""` | The time to wait for a scrape before it times out. Default: `"10s"`. |
| observability.tracesExporter | string | `""` | The exporter used to send traces. |
| oidc.adminGroups | string | `""` | The groups whose members become admins, as comma-separated names. |
| oidc.allowedGroups | string | `""` | The groups whose members may sign in, as comma-separated names. |
| oidc.clientId | string | `""` | The client ID registered with the provider. |
| oidc.clientSecret | string | `""` | The client secret registered with the provider. |
| oidc.enabled | string | `""` | Specifies whether to sign in with an external OpenID Connect provider. |
| oidc.idpName | string | `""` | The name of the provider shown on the sign-in page. |
| oidc.issuer | string | `""` | The issuer URL of the provider. |
| oidc.linkExisting | string | `""` | Specifies whether to link provider users to existing accounts with the same email address. |
| oidc.scopes | string | `""` | The scopes requested from the provider, as comma-separated names. |
| oidc.skipVerification | string | `""` | Specifies whether to skip verification of the tokens returned by the provider. |
| podAnnotations | object | `{}` | Annotations to be applied to GoToSocial pods. |
| podSecurityContext | object | `{}` | Security context applied at the pod level for GoToSocial. Default: `{"fsGroup": 1000}`. |
| probes.gotosocial.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the GoToSocial container. |
| probes.gotosocial.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the GoToSocial container health. |
| probes.gotosocial.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the GoToSocial container. |
| probes.gotosocial.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the GoToSocial container health. |
| probes.gotosocial.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the GoToSocial container. |
| probes.gotosocial.startup.spec | object | `{}` | The specification defining how the startup probe checks the GoToSocial container health. |
| replicaCount | string | `""` | The desired number of running replicas for GoToSocial. Default: `"1"`. |
| resources.gotosocial | object | `{}` | GoToSocial container resources. |
| s3.accessKeyId | string | `""` | The access key ID used to authenticate with the S3-compatible file storage. |
| s3.bucket | string | `""` | The name of the bucket used for storing GoToSocial files. |
| s3.bucketLookup | string | `""` | The way the bucket is addressed. |
| s3.endpoint | string | `""` | The bare hostname of the S3-compatible file storage endpoint. |
| s3.keyPrefix | string | `""` | The prefix added to the key of every file in the bucket. |
| s3.proxy | string | `""` | Specifies whether to serve media through GoToSocial. |
| s3.redirectUrl | string | `""` | The base URL media requests are redirected to. |
| s3.region | string | `""` | The region of the S3-compatible file storage. |
| s3.secretAccessKey | string | `""` | The secret access key used to authenticate with the S3-compatible file storage. |
| s3.ssl | string | `""` | Specifies whether to use a secure TLS connection when connecting to the S3-compatible file storage. |
| security.cookiesSamesite | string | `""` | The SameSite attribute of cookies. |
| security.cspExtraUris | string | `""` | The extra sources allowed for images and media, as comma-separated URIs. |
| security.headerFilterMode | string | `""` | The way requests are filtered by their HTTP headers. |
| security.rateLimitExceptions | string | `""` | The clients that are not rate limited, as comma-separated CIDR ranges. |
| security.rateLimitRequests | string | `""` | The number of requests allowed per client IP in five minutes. |
| security.throttlingMultiplier | string | `""` | The number of open requests allowed per CPU before throttling. |
| security.throttlingRetryAfter | string | `""` | The time throttled clients are told to wait. |
| service.nodePort | string | `""` | The optional node port to expose when the service type is NodePort. |
| service.port | string | `""` | The port on which the GoToSocial server should listen for connections. Default: `"8080"`. |
| service.type | string | `""` | The type of service used to expose GoToSocial services. Default: `"ClusterIP"`. |
| serviceAccount.annotations | object | `{}` | Annotations to be applied to the created service account. |
| serviceAccount.create | bool | `false` | Specifies whether a service account should be created for GoToSocial. |
| serviceAccount.name | string | `""` | The name of the service account used by GoToSocial pods. Default: `"${.Release.Name}-gotosocial"`. |
| statuses.cleanupCron | string | `""` | The cron schedule for cleaning up posts from other servers. |
| statuses.cleanupRemoteOlderThan | string | `""` | The age after which posts from other servers are removed. |
| statuses.maxChars | string | `""` | The maximum number of characters in a post. |
| statuses.mediaMaxFiles | string | `""` | The maximum number of media files attached to a post. |
| statuses.pollMaxOptions | string | `""` | The maximum number of options in a poll. |
| statuses.pollOptionMaxChars | string | `""` | The maximum number of characters in a poll option. |
| statuses.scheduledMaxDaily | string | `""` | The maximum number of posts an account may schedule for a day. |
| statuses.scheduledMaxTotal | string | `""` | The maximum number of scheduled posts per account. |
| storage.cache.accessMode | string | `""` | The access mode defining how the cache storage can be mounted. Default: `"ReadWriteOnce"`. |
| storage.cache.enabled | bool | `false` | Specifies whether persistent storage should be provisioned for cache storage. |
| storage.cache.mountPath | string | `""` | The path where the cache storage should be mounted on the container. Default: `"/gotosocial/.cache"`. |
| storage.cache.storage | string | `""` | The default amount of persistent storage allocated for the cache storage. Default: `"1Gi"`. |
| storage.cache.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the cache storage. Default: `"longhorn"`. |
| storage.cache.subPath | string | `""` | The subpath within the cache storage to mount to the container. Leave empty if not required. |
| storage.data.accessMode | string | `""` | The access mode defining how the data storage can be mounted. Default: `"ReadWriteOnce"`. |
| storage.data.enabled | bool | `false` | Specifies whether persistent storage should be provisioned for data storage. |
| storage.data.mountPath | string | `""` | The path where the data storage should be mounted on the container. Default: `"/gotosocial/storage"`. |
| storage.data.storage | string | `""` | The default amount of persistent storage allocated for the data storage. Default: `"1Gi"`. |
| storage.data.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the data storage. Default: `"longhorn"`. |
| storage.data.subPath | string | `""` | The subpath within the data storage to mount to the container. Leave empty if not required. |
| tls.cert | string | `""` | The PEM certificate GoToSocial serves HTTPS with. |
| tls.key | string | `""` | The PEM private key GoToSocial serves HTTPS with. |
| tls.letsencrypt.certDir | string | `""` | The directory where certificates are stored. Default: `"${.storage.data.mountPath}/certs"`. |
| tls.letsencrypt.emailAddress | string | `""` | The email address registered with Let's Encrypt. |
| tls.letsencrypt.enabled | string | `""` | Specifies whether GoToSocial obtains its own certificate from Let's Encrypt. |
| tls.letsencrypt.port | string | `""` | The port that answers Let's Encrypt challenges. Default: `"80"`. |
| tolerations | list | `[]` | The tolerations that allow GoToSocial pods to be scheduled onto tainted nodes. |
| updateStrategy | object | `{}` | The update strategy used to replace existing pods with new ones. |
