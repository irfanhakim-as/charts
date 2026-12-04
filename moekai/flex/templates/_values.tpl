{{/*
The desired number of running replicas for Flex.
*/}}
{{- define "flex.replicaCount" -}}
{{- .Values.replicaCount | default "1" | toString }}
{{- end }}

{{/*
Annotations to be applied to Flex pods.
*/}}
{{- define "flex.podAnnotations" -}}
{{- with .Values.podAnnotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Security context applied at the pod level for Flex.
*/}}
{{- define "flex.podSecurityContext" -}}
{{- $default := dict -}}
{{- if or .Values.bazarr.enabled .Values.ersatztv.enabled .Values.jackett.enabled .Values.jellyfin.enabled .Values.lidarr.enabled .Values.qbt.enabled .Values.radarr.enabled .Values.seerr.enabled .Values.sonarr.enabled -}}
{{- $_ := set $default "fsGroup" (include "flex.globalGid" . | int) -}}
{{- end -}}
{{- with merge (deepCopy .Values.podSecurityContext) $default -}}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Bazarr container image configurations.
*/}}
{{- define "flex.imageBazarrRegistry" -}}
{{- .Values.image.bazarr.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageBazarrRepository" -}}
{{- .Values.image.bazarr.repository | default "linuxserver/bazarr" | toString }}
{{- end }}

{{- define "flex.imageBazarrTag" -}}
{{- .Values.image.bazarr.tag | default "v1.5.6-ls339" | toString }}
{{- end }}

{{- define "flex.imageBazarrPullPolicy" -}}
{{- .Values.image.bazarr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
ErsatzTV container image configurations.
*/}}
{{- define "flex.imageErsatztvRegistry" -}}
{{- .Values.image.ersatztv.registry | default "docker.io" | toString }}
{{- end }}

{{- define "flex.imageErsatztvRepository" -}}
{{- .Values.image.ersatztv.repository | default "jasongdove/ersatztv" | toString }}
{{- end }}

{{- define "flex.imageErsatztvTag" -}}
{{- .Values.image.ersatztv.tag | default "v26.3.0" | toString }}
{{- end }}

{{- define "flex.imageErsatztvPullPolicy" -}}
{{- .Values.image.ersatztv.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
FlareSolverr container image configurations.
*/}}
{{- define "flex.imageFlaresolverrRegistry" -}}
{{- .Values.image.flaresolverr.registry | default "ghcr.io" | toString }}
{{- end }}

{{- define "flex.imageFlaresolverrRepository" -}}
{{- .Values.image.flaresolverr.repository | default "flaresolverr/flaresolverr" | toString }}
{{- end }}

{{- define "flex.imageFlaresolverrTag" -}}
{{- .Values.image.flaresolverr.tag | default "v3.4.6" | toString }}
{{- end }}

{{- define "flex.imageFlaresolverrPullPolicy" -}}
{{- .Values.image.flaresolverr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Jackett container image configurations.
*/}}
{{- define "flex.imageJackettRegistry" -}}
{{- .Values.image.jackett.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageJackettRepository" -}}
{{- .Values.image.jackett.repository | default "linuxserver/jackett" | toString }}
{{- end }}

{{- define "flex.imageJackettTag" -}}
{{- .Values.image.jackett.tag | default "v0.24.1261-ls329" | toString }}
{{- end }}

{{- define "flex.imageJackettPullPolicy" -}}
{{- .Values.image.jackett.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Jellyfin container image configurations.
*/}}
{{- define "flex.imageJellyfinRegistry" -}}
{{- .Values.image.jellyfin.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageJellyfinRepository" -}}
{{- .Values.image.jellyfin.repository | default "linuxserver/jellyfin" | toString }}
{{- end }}

{{- define "flex.imageJellyfinTag" -}}
{{- .Values.image.jellyfin.tag | default "10.11.6ubu2404-ls23" | toString }}
{{- end }}

{{- define "flex.imageJellyfinPullPolicy" -}}
{{- .Values.image.jellyfin.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
JellyPlex-Watched container image configurations.
*/}}
{{- define "flex.imageJellyplexWatchedRegistry" -}}
{{- .Values.image.jellyplexWatched.registry | default "ghcr.io" | toString }}
{{- end }}

{{- define "flex.imageJellyplexWatchedRepository" -}}
{{- .Values.image.jellyplexWatched.repository | default "luigi311/jellyplex-watched" | toString }}
{{- end }}

{{- define "flex.imageJellyplexWatchedTag" -}}
{{- .Values.image.jellyplexWatched.tag | default "8.5.1-alpine" | toString }}
{{- end }}

{{- define "flex.imageJellyplexWatchedPullPolicy" -}}
{{- .Values.image.jellyplexWatched.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Lidarr container image configurations.
*/}}
{{- define "flex.imageLidarrRegistry" -}}
{{- .Values.image.lidarr.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageLidarrRepository" -}}
{{- .Values.image.lidarr.repository | default "linuxserver/lidarr" | toString }}
{{- end }}

{{- define "flex.imageLidarrTag" -}}
{{- .Values.image.lidarr.tag | default "3.1.0.4875-ls15" | toString }}
{{- end }}

{{- define "flex.imageLidarrPullPolicy" -}}
{{- .Values.image.lidarr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Plex container image configurations.
*/}}
{{- define "flex.imagePlexRegistry" -}}
{{- .Values.image.plex.registry | default "index.docker.io" | toString }}
{{- end }}

{{- define "flex.imagePlexRepository" -}}
{{- .Values.image.plex.repository | default "plexinc/pms-docker" | toString }}
{{- end }}

{{- define "flex.imagePlexTag" -}}
{{- .Values.image.plex.tag | default "1.43.0.10492-121068a07" | toString }}
{{- end }}

{{- define "flex.imagePlexPullPolicy" -}}
{{- .Values.image.plex.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
qBittorrent container image configurations.
*/}}
{{- define "flex.imageQbtRegistry" -}}
{{- .Values.image.qbt.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageQbtRepository" -}}
{{- .Values.image.qbt.repository | default "linuxserver/qbittorrent" | toString }}
{{- end }}

{{- define "flex.imageQbtTag" -}}
{{- .Values.image.qbt.tag | default "5.1.4-r2-ls443" | toString }}
{{- end }}

{{- define "flex.imageQbtPullPolicy" -}}
{{- .Values.image.qbt.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Radarr container image configurations.
*/}}
{{- define "flex.imageRadarrRegistry" -}}
{{- .Values.image.radarr.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageRadarrRepository" -}}
{{- .Values.image.radarr.repository | default "linuxserver/radarr" | toString }}
{{- end }}

{{- define "flex.imageRadarrTag" -}}
{{- .Values.image.radarr.tag | default "6.0.4.10291-ls294" | toString }}
{{- end }}

{{- define "flex.imageRadarrPullPolicy" -}}
{{- .Values.image.radarr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Seerr container image configurations.
*/}}
{{- define "flex.imageSeerrRegistry" -}}
{{- .Values.image.seerr.registry | default "ghcr.io" | toString }}
{{- end }}

{{- define "flex.imageSeerrRepository" -}}
{{- .Values.image.seerr.repository | default "seerr-team/seerr" | toString }}
{{- end }}

{{- define "flex.imageSeerrTag" -}}
{{- .Values.image.seerr.tag | default "v3.5.1" | toString }}
{{- end }}

{{- define "flex.imageSeerrPullPolicy" -}}
{{- .Values.image.seerr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Sonarr container image configurations.
*/}}
{{- define "flex.imageSonarrRegistry" -}}
{{- .Values.image.sonarr.registry | default "lscr.io" | toString }}
{{- end }}

{{- define "flex.imageSonarrRepository" -}}
{{- .Values.image.sonarr.repository | default "linuxserver/sonarr" | toString }}
{{- end }}

{{- define "flex.imageSonarrTag" -}}
{{- .Values.image.sonarr.tag | default "4.0.16.2944-ls303" | toString }}
{{- end }}

{{- define "flex.imageSonarrPullPolicy" -}}
{{- .Values.image.sonarr.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Credentials used to securely authenticate and authorise the pulling of container images from private registries.
*/}}
{{- define "flex.imagePullSecrets" -}}
{{- with .Values.imagePullSecrets -}}
imagePullSecrets:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Service account configurations for Flex pods.
*/}}
{{- define "flex.serviceAccountCreate" -}}
{{- .Values.serviceAccount.create }}
{{- end }}

{{- define "flex.serviceAccountName" -}}
{{- $default := ternary (printf "%s-flex" .Release.Name) "default" .Values.serviceAccount.create }}
{{- .Values.serviceAccount.name | default $default | toString }}
{{- end }}

{{- define "flex.serviceAccountAnnotations" -}}
{{- with .Values.serviceAccount.annotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The node labels a node must have for Flex pods to be scheduled onto it.
*/}}
{{- define "flex.nodeSelector" -}}
{{- with .Values.nodeSelector -}}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The tolerations that allow Flex pods to be scheduled onto tainted nodes.
*/}}
{{- define "flex.tolerations" -}}
{{- with .Values.tolerations -}}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The scheduling constraints applied to Flex pods.
*/}}
{{- define "flex.affinity" -}}
{{- with .Values.affinity -}}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Global configurations.
*/}}
{{- define "flex.globalUid" -}}
{{- .Values.global.uid | default "1000" | toString }}
{{- end }}

{{- define "flex.globalGid" -}}
{{- .Values.global.gid | default "1000" | toString }}
{{- end }}

{{- define "flex.globalTimezone" -}}
{{- .Values.global.timezone | default "Etc/UTC" | toString }}
{{- end }}

{{- define "flex.globalUmask" -}}
{{- .Values.global.umask | toString }}
{{- end }}

{{/*
Bazarr configurations.
*/}}
{{- define "flex.bazarrDataMountPath" -}}
{{- .Values.bazarr.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.bazarrDataStorage" -}}
{{- .Values.bazarr.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.bazarrDataClaimName" -}}
{{- .Values.bazarr.dataClaimName | default (printf "%s-flex-bazarr-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.bazarrExistingSecret" -}}
{{- .Values.bazarr.existingSecret | toString }}
{{- end }}

{{/*
ErsatzTV configurations.
*/}}
{{- define "flex.ersatztvAllowSharedPlexServers" -}}
{{- .Values.ersatztv.allowSharedPlexServers | toString }}
{{- end }}

{{- define "flex.ersatztvBaseUrl" -}}
{{- .Values.ersatztv.baseUrl | toString }}
{{- end }}

{{- define "flex.ersatztvDisableVulkan" -}}
{{- .Values.ersatztv.disableVulkan | toString }}
{{- end }}

{{- define "flex.ersatztvJellyfinEnableStats" -}}
{{- .Values.ersatztv.jellyfinEnableStats | toString }}
{{- end }}

{{- define "flex.ersatztvJellyfinPageSize" -}}
{{- .Values.ersatztv.jellyfinPageSize | toString }}
{{- end }}

{{- define "flex.ersatztvMaximumUploadMb" -}}
{{- .Values.ersatztv.maximumUploadMb | toString }}
{{- end }}

{{- define "flex.ersatztvDataMountPath" -}}
{{- .Values.ersatztv.dataMountPath | default "/root/.local/share/ersatztv" | toString }}
{{- end }}

{{- define "flex.ersatztvDataStorage" -}}
{{- .Values.ersatztv.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.ersatztvDataClaimName" -}}
{{- .Values.ersatztv.dataClaimName | default (printf "%s-flex-ersatztv-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.ersatztvExistingSecret" -}}
{{- .Values.ersatztv.existingSecret | toString }}
{{- end }}

{{/*
FlareSolverr configurations.
*/}}
{{- define "flex.flaresolverrLogHtml" -}}
{{- .Values.flaresolverr.logHtml | default "false" | toString }}
{{- end }}

{{- define "flex.flaresolverrLogLevel" -}}
{{- .Values.flaresolverr.logLevel | default "info" | toString }}
{{- end }}

{{- define "flex.flaresolverrBrowserWaitTimeout" -}}
{{- .Values.flaresolverr.browserWaitTimeout | toString }}
{{- end }}

{{- define "flex.flaresolverrCaptchaSolver" -}}
{{- .Values.flaresolverr.captchaSolver | toString }}
{{- end }}

{{- define "flex.flaresolverrDisableMedia" -}}
{{- .Values.flaresolverr.disableMedia | toString }}
{{- end }}

{{- define "flex.flaresolverrHeadless" -}}
{{- .Values.flaresolverr.headless | toString }}
{{- end }}

{{- define "flex.flaresolverrLang" -}}
{{- .Values.flaresolverr.lang | toString }}
{{- end }}

{{- define "flex.flaresolverrLogFile" -}}
{{- .Values.flaresolverr.logFile | toString }}
{{- end }}

{{- define "flex.flaresolverrProxyPassword" -}}
{{- .Values.flaresolverr.proxyPassword | toString }}
{{- end }}

{{- define "flex.flaresolverrProxyUrl" -}}
{{- .Values.flaresolverr.proxyUrl | toString }}
{{- end }}

{{- define "flex.flaresolverrProxyUsername" -}}
{{- .Values.flaresolverr.proxyUsername | toString }}
{{- end }}

{{- define "flex.flaresolverrTestUrl" -}}
{{- .Values.flaresolverr.testUrl | toString }}
{{- end }}

{{- define "flex.flaresolverrExistingSecret" -}}
{{- .Values.flaresolverr.existingSecret | toString }}
{{- end }}

{{/*
Jackett configurations.
*/}}
{{- define "flex.jackettAutoUpdate" -}}
{{- .Values.jackett.autoUpdate | default "true" | toString }}
{{- end }}

{{- define "flex.jackettRunOpts" -}}
{{- .Values.jackett.runOpts | toString }}
{{- end }}

{{- define "flex.jackettDataMountPath" -}}
{{- .Values.jackett.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.jackettDataStorage" -}}
{{- .Values.jackett.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.jackettDataClaimName" -}}
{{- .Values.jackett.dataClaimName | default (printf "%s-flex-jackett-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.jackettExistingSecret" -}}
{{- .Values.jackett.existingSecret | toString }}
{{- end }}

{{/*
Jellyfin configurations.
*/}}
{{- define "flex.jellyfinPublishedServerUrl" -}}
{{- .Values.jellyfin.publishedServerUrl | toString }}
{{- end }}

{{- define "flex.jellyfinDataMountPath" -}}
{{- .Values.jellyfin.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.jellyfinDataStorage" -}}
{{- .Values.jellyfin.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.jellyfinDataClaimName" -}}
{{- .Values.jellyfin.dataClaimName | default (printf "%s-flex-jellyfin-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.jellyfinExistingSecret" -}}
{{- .Values.jellyfin.existingSecret | toString }}
{{- end }}

{{/*
JellyPlex-Watched configurations.
*/}}
{{- define "flex.jellyplexWatchedFrequency" -}}
{{- .Values.jellyplexWatched.frequency | default "3600" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedGenerateGUIDs" -}}
{{- .Values.jellyplexWatched.generateGUIDs | default "True" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedGenerateLocations" -}}
{{- .Values.jellyplexWatched.generateLocations | default "True" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedLogLevel" -}}
{{- .Values.jellyplexWatched.logLevel | default "info" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedSslBypass" -}}
{{- .Values.jellyplexWatched.sslBypass | default "False" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedBlacklistLibraries" -}}
{{- .Values.jellyplexWatched.blacklistLibraries | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedBlacklistLibraryTypes" -}}
{{- .Values.jellyplexWatched.blacklistLibraryTypes | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedBlacklistUsers" -}}
{{- .Values.jellyplexWatched.blacklistUsers | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedDryRun" -}}
{{- .Values.jellyplexWatched.dryRun | default "False" | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedLogFile" -}}
{{- .Values.jellyplexWatched.logFile | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedMarkFile" -}}
{{- .Values.jellyplexWatched.markFile | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedMaxThreads" -}}
{{- .Values.jellyplexWatched.maxThreads | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedRequestTimeout" -}}
{{- .Values.jellyplexWatched.requestTimeout | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedRunOnce" -}}
{{- .Values.jellyplexWatched.runOnce | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedWhitelistLibraries" -}}
{{- .Values.jellyplexWatched.whitelistLibraries | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedWhitelistLibraryTypes" -}}
{{- .Values.jellyplexWatched.whitelistLibraryTypes | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedWhitelistUsers" -}}
{{- .Values.jellyplexWatched.whitelistUsers | toString }}
{{- end }}

{{- define "flex.jellyplexWatchedExistingSecret" -}}
{{- .Values.jellyplexWatched.existingSecret | toString }}
{{- end }}

{{/*
JellyPlex-Watched Jellyfin configurations.
*/}}
{{- define "flex.jellyplexWatchedJellyfinSyncToPlex" -}}
{{- .Values.jellyplexWatched.jellyfin.syncToPlex | default "True" | toString }}
{{- end }}

{{/*
JellyPlex-Watched Plex configurations.
*/}}
{{- define "flex.jellyplexWatchedPlexSyncToJellyfin" -}}
{{- .Values.jellyplexWatched.plex.syncToJellyfin | default "True" | toString }}
{{- end }}

{{/*
Lidarr configurations.
*/}}
{{- define "flex.lidarrDataMountPath" -}}
{{- .Values.lidarr.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.lidarrDataStorage" -}}
{{- .Values.lidarr.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.lidarrDataClaimName" -}}
{{- .Values.lidarr.dataClaimName | default (printf "%s-flex-lidarr-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.lidarrExistingSecret" -}}
{{- .Values.lidarr.existingSecret | toString }}
{{- end }}

{{/*
Plex configurations.
*/}}
{{- define "flex.plexClaim" -}}
{{- .Values.plex.claim | toString }}
{{- end }}

{{- define "flex.plexAdvertiseIp" -}}
{{- .Values.plex.advertiseIp | toString }}
{{- end }}

{{- define "flex.plexAllowedNetworks" -}}
{{- .Values.plex.allowedNetworks | toString }}
{{- end }}

{{- define "flex.plexChangeConfigDirOwnership" -}}
{{- .Values.plex.changeConfigDirOwnership | toString }}
{{- end }}

{{- define "flex.plexDataMountPath" -}}
{{- .Values.plex.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.plexDataStorage" -}}
{{- .Values.plex.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.plexDataClaimName" -}}
{{- .Values.plex.dataClaimName | default (printf "%s-flex-plex-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.plexExistingSecret" -}}
{{- .Values.plex.existingSecret | toString }}
{{- end }}

{{/*
qBittorrent configurations.
*/}}
{{- define "flex.qbtTorrentingPort" -}}
{{- .Values.qbt.torrentingPort | default "6881" | toString }}
{{- end }}

{{- define "flex.qbtWebuiPort" -}}
{{- .Values.qbt.webuiPort | default "8080" | toString }}
{{- end }}

{{- define "flex.qbtDataMountPath" -}}
{{- .Values.qbt.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.qbtDataStorage" -}}
{{- .Values.qbt.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.qbtDataClaimName" -}}
{{- .Values.qbt.dataClaimName | default (printf "%s-flex-qbt-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.qbtExistingSecret" -}}
{{- .Values.qbt.existingSecret | toString }}
{{- end }}

{{/*
Radarr configurations.
*/}}
{{- define "flex.radarrDataMountPath" -}}
{{- .Values.radarr.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.radarrDataStorage" -}}
{{- .Values.radarr.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.radarrDataClaimName" -}}
{{- .Values.radarr.dataClaimName | default (printf "%s-flex-radarr-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.radarrExistingSecret" -}}
{{- .Values.radarr.existingSecret | toString }}
{{- end }}

{{/*
Seerr configurations.
*/}}
{{- define "flex.seerrApiKey" -}}
{{- .Values.seerr.apiKey | toString }}
{{- end }}

{{- define "flex.seerrHost" -}}
{{- .Values.seerr.host | toString }}
{{- end }}

{{- define "flex.seerrLogLevel" -}}
{{- .Values.seerr.logLevel | default "info" | toString }}
{{- end }}

{{- define "flex.seerrPort" -}}
{{- .Values.seerr.port | default "5550" | toString }}
{{- end }}

{{- define "flex.seerrDataMountPath" -}}
{{- .Values.seerr.dataMountPath | default "/app/config" | toString }}
{{- end }}

{{- define "flex.seerrDataStorage" -}}
{{- .Values.seerr.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.seerrDataClaimName" -}}
{{- .Values.seerr.dataClaimName | default (printf "%s-flex-seerr-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.seerrExistingSecret" -}}
{{- .Values.seerr.existingSecret | toString }}
{{- end }}

{{/*
Seerr database configurations.
*/}}
{{- define "flex.seerrDbType" -}}
{{- .Values.seerr.db.type | default "sqlite" | toString }}
{{- end }}

{{- define "flex.seerrDbHost" -}}
{{- .Values.seerr.db.host | toString }}
{{- end }}

{{- define "flex.seerrDbPort" -}}
{{- .Values.seerr.db.port | default "5432" | toString }}
{{- end }}

{{- define "flex.seerrDbName" -}}
{{- .Values.seerr.db.name | default "seerr" | toString }}
{{- end }}

{{- define "flex.seerrDbUser" -}}
{{- .Values.seerr.db.user | toString }}
{{- end }}

{{- define "flex.seerrDbPassword" -}}
{{- .Values.seerr.db.password | toString }}
{{- end }}

{{- define "flex.seerrDbUseSsl" -}}
{{- .Values.seerr.db.useSsl | toString }}
{{- end }}

{{- define "flex.seerrDbPoolSize" -}}
{{- .Values.seerr.db.poolSize | default "10" | toString }}
{{- end }}

{{- define "flex.seerrDbConnectTimeout" -}}
{{- .Values.seerr.db.connectTimeout | default "30000" | toString }}
{{- end }}

{{- define "flex.seerrDbLogQueries" -}}
{{- .Values.seerr.db.logQueries | toString }}
{{- end }}

{{/*
Sonarr configurations.
*/}}
{{- define "flex.sonarrDataMountPath" -}}
{{- .Values.sonarr.dataMountPath | default (include "flex.storageDataMountPath" .) | toString }}
{{- end }}

{{- define "flex.sonarrDataStorage" -}}
{{- .Values.sonarr.dataStorage | default (include "flex.storageDataStorage" .) | toString }}
{{- end }}

{{- define "flex.sonarrDataClaimName" -}}
{{- .Values.sonarr.dataClaimName | default (printf "%s-flex-sonarr-data-pvc" .Release.Name) | toString }}
{{- end }}

{{- define "flex.sonarrExistingSecret" -}}
{{- .Values.sonarr.existingSecret | toString }}
{{- end }}

{{/*
Ingress configurations.
*/}}
{{- define "flex.ingressClassName" -}}
{{- .Values.ingress.className | default "nginx" | toString }}
{{- end }}

{{- define "flex.ingressClusterIssuer" -}}
{{- .Values.ingress.clusterIssuer | default "letsencrypt-dns-prod" | toString }}
{{- end }}

{{/*
HTTPRoute configurations.
*/}}
{{- define "flex.httpRouteGatewayName" -}}
{{- .Values.httpRoute.gatewayName | default "envoy-gateway" | toString }}
{{- end }}

{{- define "flex.httpRouteGatewayNamespace" -}}
{{- .Values.httpRoute.gatewayNamespace | default "envoy-gateway-system" | toString }}
{{- end }}

{{- define "flex.httpRouteSectionName" -}}
{{- .Values.httpRoute.sectionName | default "" | toString }}
{{- end }}

{{/*
Service configurations.
*/}}
{{- define "flex.serviceType" -}}
{{- .Values.service.type | default "ClusterIP" | toString }}
{{- end }}

{{/*
Bazarr service port configurations.
*/}}
{{- define "flex.serviceBazarrNodePort" -}}
{{- .Values.service.bazarr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceBazarrPort" -}}
{{- .Values.service.bazarr.port | default "6767" | toString }}
{{- end }}

{{/*
ErsatzTV service port configurations.
*/}}
{{- define "flex.serviceErsatztvNodePort" -}}
{{- .Values.service.ersatztv.nodePort | toString }}
{{- end }}

{{- define "flex.serviceErsatztvPort" -}}
{{- .Values.service.ersatztv.port | default "8409" | toString }}
{{- end }}

{{/*
FlareSolverr service port configurations.
*/}}
{{- define "flex.serviceFlaresolverrNodePort" -}}
{{- .Values.service.flaresolverr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceFlaresolverrPort" -}}
{{- .Values.service.flaresolverr.port | default "8191" | toString }}
{{- end }}

{{/*
Jackett service port configurations.
*/}}
{{- define "flex.serviceJackettNodePort" -}}
{{- .Values.service.jackett.nodePort | toString }}
{{- end }}

{{- define "flex.serviceJackettPort" -}}
{{- .Values.service.jackett.port | default "9117" | toString }}
{{- end }}

{{/*
Jellyfin service port configurations.
*/}}
{{- define "flex.serviceJellyfinCdNodePort" -}}
{{- .Values.service.jellyfin.cd.nodePort | toString }}
{{- end }}

{{- define "flex.serviceJellyfinCdPort" -}}
{{- .Values.service.jellyfin.cd.port | default "1900" | toString }}
{{- end }}

{{- define "flex.serviceJellyfinSdNodePort" -}}
{{- .Values.service.jellyfin.sd.nodePort | toString }}
{{- end }}

{{- define "flex.serviceJellyfinSdPort" -}}
{{- .Values.service.jellyfin.sd.port | default "7359" | toString }}
{{- end }}

{{- define "flex.serviceJellyfinWebNodePort" -}}
{{- .Values.service.jellyfin.web.nodePort | toString }}
{{- end }}

{{- define "flex.serviceJellyfinWebPort" -}}
{{- .Values.service.jellyfin.web.port | default "8096" | toString }}
{{- end }}

{{/*
Lidarr service port configurations.
*/}}
{{- define "flex.serviceLidarrNodePort" -}}
{{- .Values.service.lidarr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceLidarrPort" -}}
{{- .Values.service.lidarr.port | default "8686" | toString }}
{{- end }}

{{/*
Plex service port configurations.
*/}}
{{- define "flex.servicePlexNodePort" -}}
{{- .Values.service.plex.nodePort | toString }}
{{- end }}

{{- define "flex.servicePlexPort" -}}
{{- .Values.service.plex.port | default "32400" | toString }}
{{- end }}

{{/*
qBittorrent service port configurations.
*/}}
{{- define "flex.serviceQbtTorrentNodePort" -}}
{{- .Values.service.qbt.torrent.nodePort | toString }}
{{- end }}

{{- define "flex.serviceQbtTorrentPort" -}}
{{- .Values.service.qbt.torrent.port | default (include "flex.qbtTorrentingPort" .) | toString }}
{{- end }}

{{- define "flex.serviceQbtWebNodePort" -}}
{{- .Values.service.qbt.web.nodePort | toString }}
{{- end }}

{{- define "flex.serviceQbtWebPort" -}}
{{- .Values.service.qbt.web.port | default (include "flex.qbtWebuiPort" .) | toString }}
{{- end }}

{{/*
Radarr service port configurations.
*/}}
{{- define "flex.serviceRadarrNodePort" -}}
{{- .Values.service.radarr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceRadarrPort" -}}
{{- .Values.service.radarr.port | default "7878" | toString }}
{{- end }}

{{/*
Seerr service port configurations.
*/}}
{{- define "flex.serviceSeerrNodePort" -}}
{{- .Values.service.seerr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceSeerrPort" -}}
{{- .Values.service.seerr.port | default "5550" | toString }}
{{- end }}

{{/*
Sonarr service port configurations.
*/}}
{{- define "flex.serviceSonarrNodePort" -}}
{{- .Values.service.sonarr.nodePort | toString }}
{{- end }}

{{- define "flex.serviceSonarrPort" -}}
{{- .Values.service.sonarr.port | default "8989" | toString }}
{{- end }}

{{/*
Data storage configurations.
*/}}
{{- define "flex.storageDataAccessMode" -}}
{{- .Values.storage.data.accessMode | default "ReadWriteOnce" | toString }}
{{- end }}

{{- define "flex.storageDataMountPath" -}}
{{- .Values.storage.data.mountPath | default "/config" | toString }}
{{- end }}

{{- define "flex.storageDataSubPath" -}}
{{- .Values.storage.data.subPath | toString }}
{{- end }}

{{- define "flex.storageDataStorage" -}}
{{- .Values.storage.data.storage | default "1Gi" | toString }}
{{- end }}

{{- define "flex.storageDataStorageClassName" -}}
{{- .Values.storage.data.storageClassName | default "longhorn" | toString }}
{{- end }}

{{/*
Downloads storage configurations.
*/}}
{{- define "flex.storageDownloadsAccessMode" -}}
{{- .Values.storage.downloads.accessMode | default "ReadWriteMany" | toString }}
{{- end }}

{{- define "flex.storageDownloadsMountPath" -}}
{{- .Values.storage.downloads.mountPath | default "/downloads" | toString }}
{{- end }}

{{- define "flex.storageDownloadsSubPath" -}}
{{- .Values.storage.downloads.subPath | toString }}
{{- end }}

{{- define "flex.storageDownloadsStorage" -}}
{{- .Values.storage.downloads.storage | default "1Gi" | toString }}
{{- end }}

{{- define "flex.storageDownloadsStorageClassName" -}}
{{- .Values.storage.downloads.storageClassName | default "longhorn" | toString }}
{{- end }}

{{/*
Global storage configurations.
*/}}
{{- define "flex.storageGlobalAccessMode" -}}
{{- .Values.storage.global.accessMode | default "ReadWriteMany" | toString }}
{{- end }}

{{- define "flex.storageGlobalMountPath" -}}
{{- .Values.storage.global.mountPath | default "/flex" | toString }}
{{- end }}

{{- define "flex.storageGlobalSubPath" -}}
{{- .Values.storage.global.subPath | toString }}
{{- end }}

{{- define "flex.storageGlobalStorage" -}}
{{- .Values.storage.global.storage | default "1Gi" | toString }}
{{- end }}

{{- define "flex.storageGlobalStorageClassName" -}}
{{- .Values.storage.global.storageClassName | default "longhorn" | toString }}
{{- end }}

{{/*
Media storage configurations.
*/}}
{{- define "flex.storageMediaAccessMode" -}}
{{- .Values.storage.media.accessMode | default "ReadWriteMany" | toString }}
{{- end }}

{{- define "flex.storageMediaMountPath" -}}
{{- .Values.storage.media.mountPath | default "/data" | toString }}
{{- end }}

{{- define "flex.storageMediaSubPath" -}}
{{- .Values.storage.media.subPath | toString }}
{{- end }}

{{- define "flex.storageMediaStorage" -}}
{{- .Values.storage.media.storage | default "1Gi" | toString }}
{{- end }}

{{- define "flex.storageMediaStorageClassName" -}}
{{- .Values.storage.media.storageClassName | default "longhorn" | toString }}
{{- end }}

{{/*
SMB storage configurations.
*/}}
{{- define "flex.smbAccessMode" -}}
{{- .Values.smb.accessMode | default "ReadWriteMany" | toString }}
{{- end }}

{{- define "flex.smbPvStorage" -}}
{{- .Values.smb.pvStorage | default "100Gi" | toString }}
{{- end }}

{{- define "flex.smbPvcStorage" -}}
{{- .Values.smb.pvcStorage | default "1Gi" | toString }}
{{- end }}

{{- define "flex.smbSecretName" -}}
{{- .Values.smb.secretName | default "smbcreds" | toString }}
{{- end }}

{{- define "flex.smbSecretNamespace" -}}
{{- .Values.smb.secretNamespace | default "default" | toString }}
{{- end }}

{{- define "flex.smbShare" -}}
{{- .Values.smb.share | toString }}
{{- end }}

{{- define "flex.smbStorageClassName" -}}
{{- .Values.smb.storageClassName | default "smb" | toString }}
{{- end }}
