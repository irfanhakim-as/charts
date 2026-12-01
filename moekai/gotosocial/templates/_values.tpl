{{/*
The desired number of running replicas for GoToSocial.
*/}}
{{- define "gotosocial.replicaCount" -}}
{{- .Values.replicaCount | default "1" | toString }}
{{- end }}

{{/*
Annotations to be applied to GoToSocial pods.
*/}}
{{- define "gotosocial.podAnnotations" -}}
{{- with .Values.podAnnotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Security context applied at the pod level for GoToSocial.
*/}}
{{- define "gotosocial.podSecurityContext" -}}
securityContext:
  {{- toYaml (merge (dict) .Values.podSecurityContext (dict "fsGroup" 1000)) | nindent 2 }}
{{- end }}

{{/*
Security context applied at the GoToSocial container level.
*/}}
{{- define "gotosocial.containerSecurityContext" -}}
{{- with .Values.containerSecurityContext -}}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Container images used for GoToSocial.
*/}}
{{- define "gotosocial.imageRegistry" -}}
{{- .Values.image.gotosocial.registry | default "docker.io" | toString }}
{{- end }}

{{- define "gotosocial.imageRepository" -}}
{{- .Values.image.gotosocial.repository | default "superseriousbusiness/gotosocial" | toString }}
{{- end }}

{{- define "gotosocial.imageTag" -}}
{{- .Values.image.gotosocial.tag | default .Chart.AppVersion | toString }}
{{- end }}

{{- define "gotosocial.imagePullPolicy" -}}
{{- .Values.image.gotosocial.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{- define "gotosocial.initImageRegistry" -}}
{{- .Values.image.init.registry | default "docker.io" | toString }}
{{- end }}

{{- define "gotosocial.initImageRepository" -}}
{{- .Values.image.init.repository | default "busybox" | toString }}
{{- end }}

{{- define "gotosocial.initImageTag" -}}
{{- .Values.image.init.tag | default "1.36.1" | toString }}
{{- end }}

{{- define "gotosocial.initImagePullPolicy" -}}
{{- .Values.image.init.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Credentials used to securely authenticate and authorise the pulling of container images from private registries.
*/}}
{{- define "gotosocial.imagePullSecrets" -}}
{{- with .Values.imagePullSecrets -}}
imagePullSecrets:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Service account configurations for GoToSocial pods.
*/}}
{{- define "gotosocial.serviceAccountCreate" -}}
{{- .Values.serviceAccount.create }}
{{- end }}

{{- define "gotosocial.serviceAccountName" -}}
{{- $default := ternary (printf "%s-gotosocial" .Release.Name) "default" .Values.serviceAccount.create }}
{{- .Values.serviceAccount.name | default $default | toString }}
{{- end }}

{{- define "gotosocial.serviceAccountAnnotations" -}}
{{- with .Values.serviceAccount.annotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The node labels a node must have for GoToSocial pods to be scheduled onto it.
*/}}
{{- define "gotosocial.nodeSelector" -}}
{{- with .Values.nodeSelector -}}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The tolerations that allow GoToSocial pods to be scheduled onto tainted nodes.
*/}}
{{- define "gotosocial.tolerations" -}}
{{- with .Values.tolerations -}}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The scheduling constraints applied to GoToSocial pods.
*/}}
{{- define "gotosocial.affinity" -}}
{{- with .Values.affinity -}}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Additional environment variables to be set on the GoToSocial container.
*/}}
{{- define "gotosocial.extraEnv" -}}
{{- with .Values.extraEnv -}}
env:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Additional volumes to be added to GoToSocial pods.
*/}}
{{- define "gotosocial.extraVolumes" -}}
{{- with .Values.extraVolumes -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
Additional volume mounts to be added to the GoToSocial container.
*/}}
{{- define "gotosocial.extraVolumeMounts" -}}
{{- with .Values.extraVolumeMounts -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
GoToSocial configurations.
*/}}
{{- define "gotosocial.domain" -}}
{{- .Values.gotosocial.domain | toString }}
{{- end }}

{{- define "gotosocial.accountDomain" -}}
{{- .Values.gotosocial.accountDomain | toString }}
{{- end }}

{{- define "gotosocial.protocol" -}}
{{- .Values.gotosocial.protocol | toString }}
{{- end }}

{{- define "gotosocial.existingSecret" -}}
{{- .Values.gotosocial.existingSecret | toString }}
{{- end }}

{{- define "gotosocial.timezone" -}}
{{- .Values.gotosocial.timezone | toString }}
{{- end }}

{{- define "gotosocial.applicationName" -}}
{{- .Values.gotosocial.applicationName | toString }}
{{- end }}

{{- define "gotosocial.landingPageUser" -}}
{{- .Values.gotosocial.landingPageUser | toString }}
{{- end }}

{{- define "gotosocial.initScript" -}}
{{- .Values.gotosocial.initScript | toString }}
{{- end }}

{{/*
Account configurations.
*/}}
{{- define "gotosocial.accountsRegistrationOpen" -}}
{{- .Values.accounts.registrationOpen | toString }}
{{- end }}

{{- define "gotosocial.accountsReasonRequired" -}}
{{- .Values.accounts.reasonRequired | toString }}
{{- end }}

{{- define "gotosocial.accountsRegistrationDailyLimit" -}}
{{- .Values.accounts.registrationDailyLimit | toString }}
{{- end }}

{{- define "gotosocial.accountsRegistrationBacklogLimit" -}}
{{- .Values.accounts.registrationBacklogLimit | toString }}
{{- end }}

{{- define "gotosocial.accountsAllowCustomCss" -}}
{{- .Values.accounts.allowCustomCss | toString }}
{{- end }}

{{- define "gotosocial.accountsCustomCssLength" -}}
{{- .Values.accounts.customCssLength | toString }}
{{- end }}

{{- define "gotosocial.accountsMaxProfileFields" -}}
{{- .Values.accounts.maxProfileFields | toString }}
{{- end }}

{{/*
File storage configurations.
*/}}
{{- define "gotosocial.filesBackend" -}}
{{- .Values.files.backend | toString }}
{{- end }}

{{- define "gotosocial.filesUploadPath" -}}
{{- $backend := include "gotosocial.filesBackend" . -}}
{{- $default := ternary (include "gotosocial.dataMountPath" .) "" (or (eq $backend "") (eq $backend "local")) -}}
{{- .Values.files.uploadPath | default $default | toString }}
{{- end }}

{{/*
Instance configurations.
*/}}
{{- define "gotosocial.instanceFederationMode" -}}
{{- .Values.instance.federationMode | toString }}
{{- end }}

{{- define "gotosocial.instanceFederationSpamFilter" -}}
{{- .Values.instance.federationSpamFilter | toString }}
{{- end }}

{{- define "gotosocial.instanceLanguages" -}}
{{- .Values.instance.languages | toString }}
{{- end }}

{{- define "gotosocial.instanceDirectoryMode" -}}
{{- .Values.instance.directoryMode | toString }}
{{- end }}

{{- define "gotosocial.instanceStatsMode" -}}
{{- .Values.instance.statsMode | toString }}
{{- end }}

{{- define "gotosocial.instanceExposePeers" -}}
{{- .Values.instance.expose.peers | toString }}
{{- end }}

{{- define "gotosocial.instanceExposeBlocklist" -}}
{{- .Values.instance.expose.blocklist | toString }}
{{- end }}

{{- define "gotosocial.instanceExposeBlocklistWeb" -}}
{{- .Values.instance.expose.blocklistWeb | toString }}
{{- end }}

{{- define "gotosocial.instanceExposeAllowlist" -}}
{{- .Values.instance.expose.allowlist | toString }}
{{- end }}

{{- define "gotosocial.instanceExposeAllowlistWeb" -}}
{{- .Values.instance.expose.allowlistWeb | toString }}
{{- end }}

{{- define "gotosocial.instanceExposePublicTimeline" -}}
{{- .Values.instance.expose.publicTimeline | toString }}
{{- end }}

{{- define "gotosocial.instanceExposeCustomEmojis" -}}
{{- .Values.instance.expose.customEmojis | toString }}
{{- end }}

{{- define "gotosocial.instanceDeliverToSharedInboxes" -}}
{{- .Values.instance.deliverToSharedInboxes | toString }}
{{- end }}

{{- define "gotosocial.instanceInjectMastodonVersion" -}}
{{- .Values.instance.injectMastodonVersion | toString }}
{{- end }}

{{- define "gotosocial.instanceAllowBackdatingStatuses" -}}
{{- .Values.instance.allowBackdatingStatuses | toString }}
{{- end }}

{{- define "gotosocial.instanceRobotsAllowIndexing" -}}
{{- .Values.instance.robotsAllowIndexing | toString }}
{{- end }}

{{- define "gotosocial.instanceSubscriptionsProcessCron" -}}
{{- .Values.instance.subscriptionsProcessCron | toString }}
{{- end }}

{{- define "gotosocial.instanceSenderMultiplier" -}}
{{- .Values.instance.senderMultiplier | toString }}
{{- end }}

{{/*
Logging configurations.
*/}}
{{- define "gotosocial.logLevel" -}}
{{- .Values.logging.level | toString }}
{{- end }}

{{- define "gotosocial.logFormat" -}}
{{- .Values.logging.format | toString }}
{{- end }}

{{- define "gotosocial.logTimestampFormat" -}}
{{- .Values.logging.timestampFormat | toString }}
{{- end }}

{{- define "gotosocial.logDbQueries" -}}
{{- .Values.logging.dbQueries | toString }}
{{- end }}

{{- define "gotosocial.logClientIp" -}}
{{- .Values.logging.clientIp | toString }}
{{- end }}

{{- define "gotosocial.syslogEnabled" -}}
{{- .Values.logging.syslog.enabled | toString }}
{{- end }}

{{- define "gotosocial.syslogProtocol" -}}
{{- .Values.logging.syslog.protocol | toString }}
{{- end }}

{{- define "gotosocial.syslogAddress" -}}
{{- .Values.logging.syslog.address | toString }}
{{- end }}

{{/*
Mail configurations.
*/}}
{{- define "gotosocial.smtpHost" -}}
{{- .Values.mail.smtp.host | toString }}
{{- end }}

{{- define "gotosocial.smtpPort" -}}
{{- .Values.mail.smtp.port | toString }}
{{- end }}

{{- define "gotosocial.smtpUser" -}}
{{- .Values.mail.smtp.user | toString }}
{{- end }}

{{- define "gotosocial.smtpPassword" -}}
{{- .Values.mail.smtp.password | toString }}
{{- end }}

{{- define "gotosocial.mailFrom" -}}
{{- .Values.mail.from | toString }}
{{- end }}

{{- define "gotosocial.mailFromDisplayName" -}}
{{- .Values.mail.fromDisplayName | toString }}
{{- end }}

{{- define "gotosocial.mailDiscloseRecipients" -}}
{{- .Values.mail.discloseRecipients | toString }}
{{- end }}

{{/*
Media configurations.
*/}}
{{- define "gotosocial.mediaDescriptionMinChars" -}}
{{- .Values.media.descriptionMinChars | toString }}
{{- end }}

{{- define "gotosocial.mediaDescriptionMaxChars" -}}
{{- .Values.media.descriptionMaxChars | toString }}
{{- end }}

{{- define "gotosocial.mediaLocalMaxSize" -}}
{{- .Values.media.localMaxSize | toString }}
{{- end }}

{{- define "gotosocial.mediaRemoteMaxSize" -}}
{{- .Values.media.remoteMaxSize | toString }}
{{- end }}

{{- define "gotosocial.mediaEmojiLocalMaxSize" -}}
{{- .Values.media.emojiLocalMaxSize | toString }}
{{- end }}

{{- define "gotosocial.mediaEmojiRemoteMaxSize" -}}
{{- .Values.media.emojiRemoteMaxSize | toString }}
{{- end }}

{{- define "gotosocial.mediaImageSizeHint" -}}
{{- .Values.media.imageSizeHint | toString }}
{{- end }}

{{- define "gotosocial.mediaVideoSizeHint" -}}
{{- .Values.media.videoSizeHint | toString }}
{{- end }}

{{- define "gotosocial.mediaThumbMaxPixels" -}}
{{- .Values.media.thumbMaxPixels | toString }}
{{- end }}

{{- define "gotosocial.mediaFfmpegPoolSize" -}}
{{- .Values.media.ffmpegPoolSize | toString }}
{{- end }}

{{- define "gotosocial.mediaRemoteCacheDuration" -}}
{{- .Values.media.remoteCacheDuration | toString }}
{{- end }}

{{- define "gotosocial.mediaCleanupCron" -}}
{{- .Values.media.cleanupCron | toString }}
{{- end }}

{{/*
Network configurations.
*/}}
{{- define "gotosocial.networkPort" -}}
{{- .Values.network.port | default "8080" | toString }}
{{- end }}

{{- define "gotosocial.networkHost" -}}
{{- .Values.network.host | toString }}
{{- end }}

{{- define "gotosocial.networkTrustProxy" -}}
{{- .Values.network.trustProxy | toString }}
{{- end }}

{{- define "gotosocial.requestIdHeader" -}}
{{- .Values.network.requestIdHeader | toString }}
{{- end }}

{{/*
Observability configurations.
*/}}
{{- define "gotosocial.tracesExporter" -}}
{{- .Values.observability.tracesExporter | toString }}
{{- end }}

{{- define "gotosocial.tracingEnabled" -}}
{{- ne (include "gotosocial.tracesExporter" .) "" }}
{{- end }}

{{- define "gotosocial.otlpEndpoint" -}}
{{- .Values.observability.otlpEndpoint | toString }}
{{- end }}

{{- define "gotosocial.prometheusEnabled" -}}
{{- .Values.observability.prometheus.enabled }}
{{- end }}

{{- define "gotosocial.metricsExporter" -}}
{{- ternary "prometheus" "" (eq (include "gotosocial.prometheusEnabled" .) "true") }}
{{- end }}

{{- define "gotosocial.prometheusHost" -}}
{{- ternary "0.0.0.0" "" (eq (include "gotosocial.prometheusEnabled" .) "true") }}
{{- end }}

{{- define "gotosocial.prometheusPort" -}}
{{- .Values.observability.prometheus.port | default "9464" | toString }}
{{- end }}

{{- define "gotosocial.serviceMonitorEnabled" -}}
{{- and (eq (include "gotosocial.prometheusEnabled" .) "true") .Values.observability.prometheus.serviceMonitor.enabled }}
{{- end }}

{{- define "gotosocial.serviceMonitorNamespace" -}}
{{- .Values.observability.prometheus.serviceMonitor.namespace | default .Release.Namespace | toString }}
{{- end }}

{{- define "gotosocial.serviceMonitorInterval" -}}
{{- .Values.observability.prometheus.serviceMonitor.interval | default "30s" | toString }}
{{- end }}

{{- define "gotosocial.serviceMonitorScrapeTimeout" -}}
{{- .Values.observability.prometheus.serviceMonitor.scrapeTimeout | default "10s" | toString }}
{{- end }}

{{- define "gotosocial.serviceMonitorLabels" -}}
{{- with .Values.observability.prometheus.serviceMonitor.labels -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
OpenID Connect configurations.
*/}}
{{- define "gotosocial.oidcEnabled" -}}
{{- .Values.oidc.enabled | toString }}
{{- end }}

{{- define "gotosocial.oidcIdpName" -}}
{{- .Values.oidc.idpName | toString }}
{{- end }}

{{- define "gotosocial.oidcIssuer" -}}
{{- .Values.oidc.issuer | toString }}
{{- end }}

{{- define "gotosocial.oidcClientId" -}}
{{- .Values.oidc.clientId | toString }}
{{- end }}

{{- define "gotosocial.oidcClientSecret" -}}
{{- .Values.oidc.clientSecret | toString }}
{{- end }}

{{- define "gotosocial.oidcScopes" -}}
{{- .Values.oidc.scopes | toString }}
{{- end }}

{{- define "gotosocial.oidcLinkExisting" -}}
{{- .Values.oidc.linkExisting | toString }}
{{- end }}

{{- define "gotosocial.oidcAllowedGroups" -}}
{{- .Values.oidc.allowedGroups | toString }}
{{- end }}

{{- define "gotosocial.oidcAdminGroups" -}}
{{- .Values.oidc.adminGroups | toString }}
{{- end }}

{{- define "gotosocial.oidcSkipVerification" -}}
{{- .Values.oidc.skipVerification | toString }}
{{- end }}

{{/*
S3-compatible file storage configurations.
*/}}
{{- define "gotosocial.s3AccessKeyId" -}}
{{- .Values.s3.accessKeyId | toString }}
{{- end }}

{{- define "gotosocial.s3SecretAccessKey" -}}
{{- .Values.s3.secretAccessKey | toString }}
{{- end }}

{{- define "gotosocial.s3Bucket" -}}
{{- .Values.s3.bucket | toString }}
{{- end }}

{{- define "gotosocial.s3Endpoint" -}}
{{- .Values.s3.endpoint | toString }}
{{- end }}

{{- define "gotosocial.s3Region" -}}
{{- .Values.s3.region | toString }}
{{- end }}

{{- define "gotosocial.s3Ssl" -}}
{{- .Values.s3.ssl | toString }}
{{- end }}

{{- define "gotosocial.s3Proxy" -}}
{{- .Values.s3.proxy | toString }}
{{- end }}

{{- define "gotosocial.s3RedirectUrl" -}}
{{- .Values.s3.redirectUrl | toString }}
{{- end }}

{{- define "gotosocial.s3BucketLookup" -}}
{{- .Values.s3.bucketLookup | toString }}
{{- end }}

{{- define "gotosocial.s3KeyPrefix" -}}
{{- .Values.s3.keyPrefix | toString }}
{{- end }}

{{/*
Security configurations.
*/}}
{{- define "gotosocial.cookiesSamesite" -}}
{{- .Values.security.cookiesSamesite | toString }}
{{- end }}

{{- define "gotosocial.cspExtraUris" -}}
{{- .Values.security.cspExtraUris | toString }}
{{- end }}

{{- define "gotosocial.headerFilterMode" -}}
{{- .Values.security.headerFilterMode | toString }}
{{- end }}

{{- define "gotosocial.rateLimitRequests" -}}
{{- .Values.security.rateLimitRequests | toString }}
{{- end }}

{{- define "gotosocial.rateLimitExceptions" -}}
{{- .Values.security.rateLimitExceptions | toString }}
{{- end }}

{{- define "gotosocial.throttlingMultiplier" -}}
{{- .Values.security.throttlingMultiplier | toString }}
{{- end }}

{{- define "gotosocial.throttlingRetryAfter" -}}
{{- .Values.security.throttlingRetryAfter | toString }}
{{- end }}

{{/*
Status configurations.
*/}}
{{- define "gotosocial.statusesMaxChars" -}}
{{- .Values.statuses.maxChars | toString }}
{{- end }}

{{- define "gotosocial.statusesPollMaxOptions" -}}
{{- .Values.statuses.pollMaxOptions | toString }}
{{- end }}

{{- define "gotosocial.statusesPollOptionMaxChars" -}}
{{- .Values.statuses.pollOptionMaxChars | toString }}
{{- end }}

{{- define "gotosocial.statusesMediaMaxFiles" -}}
{{- .Values.statuses.mediaMaxFiles | toString }}
{{- end }}

{{- define "gotosocial.statusesScheduledMaxTotal" -}}
{{- .Values.statuses.scheduledMaxTotal | toString }}
{{- end }}

{{- define "gotosocial.statusesScheduledMaxDaily" -}}
{{- .Values.statuses.scheduledMaxDaily | toString }}
{{- end }}

{{- define "gotosocial.statusesCleanupCron" -}}
{{- .Values.statuses.cleanupCron | toString }}
{{- end }}

{{- define "gotosocial.statusesCleanupRemoteOlderThan" -}}
{{- .Values.statuses.cleanupRemoteOlderThan | toString }}
{{- end }}

{{/*
TLS configurations for serving HTTPS directly from GoToSocial.
*/}}
{{- define "gotosocial.tlsCert" -}}
{{- .Values.tls.cert | toString }}
{{- end }}

{{- define "gotosocial.tlsKey" -}}
{{- .Values.tls.key | toString }}
{{- end }}

{{- define "gotosocial.tlsEnabled" -}}
{{- ne (include "gotosocial.tlsCert" .) "" }}
{{- end }}

{{- define "gotosocial.tlsCertPath" -}}
{{- ternary "/gotosocial/tls/tls.crt" "" (eq (include "gotosocial.tlsEnabled" .) "true") }}
{{- end }}

{{- define "gotosocial.tlsKeyPath" -}}
{{- ternary "/gotosocial/tls/tls.key" "" (eq (include "gotosocial.tlsEnabled" .) "true") }}
{{- end }}

{{- define "gotosocial.letsencryptEnabled" -}}
{{- .Values.tls.letsencrypt.enabled }}
{{- end }}

{{- define "gotosocial.letsencryptPort" -}}
{{- .Values.tls.letsencrypt.port | default "80" | toString }}
{{- end }}

{{- define "gotosocial.letsencryptCertDir" -}}
{{- .Values.tls.letsencrypt.certDir | default (printf "%s/certs" (include "gotosocial.dataMountPath" .)) | toString }}
{{- end }}

{{- define "gotosocial.letsencryptEmailAddress" -}}
{{- .Values.tls.letsencrypt.emailAddress | toString }}
{{- end }}

{{/*
Database configurations.
*/}}
{{- define "gotosocial.dbType" -}}
{{- $type := .Values.db.type | default "sqlite" | toString -}}
{{- if not (has $type (list "sqlite" "postgres")) -}}
{{- fail (printf "db.type must be \"sqlite\" or \"postgres\", got %q" $type) }}
{{- end }}
{{- $type }}
{{- end }}

{{- define "gotosocial.dbHost" -}}
{{- .Values.db.host | toString }}
{{- end }}

{{- define "gotosocial.dbPort" -}}
{{- .Values.db.port | default "5432" | toString }}
{{- end }}

{{- define "gotosocial.dbName" -}}
{{- .Values.db.name | toString }}
{{- end }}

{{- define "gotosocial.dbUser" -}}
{{- .Values.db.user | toString }}
{{- end }}

{{- define "gotosocial.dbPassword" -}}
{{- .Values.db.password | toString }}
{{- end }}

{{- define "gotosocial.dbSslMode" -}}
{{- .Values.db.sslMode | toString }}
{{- end }}

{{- define "gotosocial.dbSslCaCert" -}}
{{- .Values.db.sslCaCert | toString }}
{{- end }}

{{- define "gotosocial.dbSslCaCertPath" -}}
{{- ternary "/gotosocial/db/ca.crt" "" (ne (include "gotosocial.dbSslCaCert" .) "") }}
{{- end }}

{{- define "gotosocial.dbMaxOpenConnsMultiplier" -}}
{{- .Values.db.maxOpenConnsMultiplier | toString }}
{{- end }}

{{- define "gotosocial.dbConnectionString" -}}
{{- .Values.db.connectionString | toString }}
{{- end }}

{{- define "gotosocial.dbSqlitePath" -}}
{{- .Values.db.sqlitePath | default (printf "%s/sqlite.db" (include "gotosocial.dataMountPath" .)) | toString }}
{{- end }}

{{- define "gotosocial.dbSqliteJournalMode" -}}
{{- .Values.db.sqliteJournalMode | toString }}
{{- end }}

{{- define "gotosocial.dbSqliteSynchronous" -}}
{{- .Values.db.sqliteSynchronous | toString }}
{{- end }}

{{- define "gotosocial.dbSqliteCacheSize" -}}
{{- .Values.db.sqliteCacheSize | toString }}
{{- end }}

{{- define "gotosocial.dbSqliteBusyTimeout" -}}
{{- .Values.db.sqliteBusyTimeout | toString }}
{{- end }}

{{- define "gotosocial.dbAddress" -}}
{{- ternary (include "gotosocial.dbHost" .) (include "gotosocial.dbSqlitePath" .) (eq (include "gotosocial.dbType" .) "postgres") }}
{{- end }}

{{/*
Ingress configurations.
*/}}
{{- define "gotosocial.ingressDomain" -}}
{{- $domain := include "gotosocial.domain" . }}
{{- ternary $domain "" (and .Values.ingress.enabled (ne $domain "") (ne $domain "localhost")) }}
{{- end }}

{{- define "gotosocial.ingressClassName" -}}
{{- .Values.ingress.className | default "nginx" | toString }}
{{- end }}

{{- define "gotosocial.clusterIssuer" -}}
{{- .Values.ingress.clusterIssuer | default "letsencrypt-dns-prod" | toString }}
{{- end }}

{{- define "gotosocial.tlsSecretName" -}}
{{- .Values.ingress.tlsSecretName | default (printf "%s-gotosocial-tls-cert" .Release.Name) | toString }}
{{- end }}

{{/*
HTTPRoute configurations.
*/}}
{{- define "gotosocial.httpRouteDomain" -}}
{{- $domain := include "gotosocial.domain" . }}
{{- ternary $domain "" (and .Values.httpRoute.enabled (ne $domain "") (ne $domain "localhost")) }}
{{- end }}

{{- define "gotosocial.httpRouteGatewayName" -}}
{{- .Values.httpRoute.gatewayName | default "envoy-gateway" | toString }}
{{- end }}

{{- define "gotosocial.httpRouteGatewayNamespace" -}}
{{- .Values.httpRoute.gatewayNamespace | default "envoy-gateway-system" | toString }}
{{- end }}

{{- define "gotosocial.httpRouteSectionName" -}}
{{- .Values.httpRoute.sectionName | toString }}
{{- end }}

{{- define "gotosocial.httpRouteAnnotations" -}}
{{- with .Values.httpRoute.annotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{- define "gotosocial.httpRouteHostnames" -}}
{{- concat (list (include "gotosocial.domain" .)) (.Values.httpRoute.extraHostnames | default list) | uniq | toYaml }}
{{- end }}

{{- define "gotosocial.httpRouteBackendTrafficPolicy" -}}
{{- with .Values.httpRoute.backendTrafficPolicy -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{- define "gotosocial.httpRouteSecurityPolicy" -}}
{{- with .Values.httpRoute.securityPolicy -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{- define "gotosocial.httpRouteAccountDomain" -}}
{{- $domain := include "gotosocial.domain" . }}
{{- $accountDomain := include "gotosocial.accountDomain" . }}
{{- $redirect := ne (.Values.httpRoute.accountDomainRedirect | toString) "false" }}
{{- ternary $accountDomain "" (and $redirect (ne (include "gotosocial.httpRouteDomain" .) "") (ne $accountDomain "") (ne $accountDomain $domain)) }}
{{- end }}

{{/*
Service configurations.
*/}}
{{- define "gotosocial.serviceNodePort" -}}
{{- $type := .Values.service.type | default "ClusterIP" | toString }}
{{- $nodePort := .Values.service.nodePort | toString }}
{{- ternary $nodePort "" (and (eq $type "NodePort") (ne $nodePort "")) }}
{{- end }}

{{- define "gotosocial.servicePort" -}}
{{- .Values.service.port | default "8080" | toString }}
{{- end }}

{{- define "gotosocial.serviceType" -}}
{{- .Values.service.type | default "ClusterIP" | toString }}
{{- end }}

{{/*
Storage configurations.
*/}}
{{- define "gotosocial.dataPersistence" -}}
{{- .Values.storage.data.enabled }}
{{- end }}

{{- define "gotosocial.dataAccessMode" -}}
{{- .Values.storage.data.accessMode | default "ReadWriteOnce" | toString }}
{{- end }}

{{- define "gotosocial.dataMountPath" -}}
{{- .Values.storage.data.mountPath | default "/gotosocial/storage" | toString }}
{{- end }}

{{- define "gotosocial.dataSubPath" -}}
{{- .Values.storage.data.subPath | toString }}
{{- end }}

{{- define "gotosocial.dataStorage" -}}
{{- .Values.storage.data.storage | default "1Gi" | toString }}
{{- end }}

{{- define "gotosocial.dataStorageClassName" -}}
{{- .Values.storage.data.storageClassName | default "longhorn" | toString }}
{{- end }}

{{- define "gotosocial.cachePersistence" -}}
{{- .Values.storage.cache.enabled }}
{{- end }}

{{- define "gotosocial.cacheAccessMode" -}}
{{- .Values.storage.cache.accessMode | default "ReadWriteOnce" | toString }}
{{- end }}

{{- define "gotosocial.cacheMountPath" -}}
{{- .Values.storage.cache.mountPath | default "/gotosocial/.cache" | toString }}
{{- end }}

{{- define "gotosocial.cacheSubPath" -}}
{{- .Values.storage.cache.subPath | toString }}
{{- end }}

{{- define "gotosocial.cacheStorage" -}}
{{- .Values.storage.cache.storage | default "1Gi" | toString }}
{{- end }}

{{- define "gotosocial.cacheStorageClassName" -}}
{{- .Values.storage.cache.storageClassName | default "longhorn" | toString }}
{{- end }}

{{/*
Resource requirements and limits for GoToSocial containers.
*/}}
{{- define "gotosocial.resources" -}}
resources:
  {{- toYaml .Values.resources.gotosocial | nindent 2 }}
{{- end }}
