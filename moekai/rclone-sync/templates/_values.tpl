{{/*
Annotations to be applied to Rclone Sync pods.
*/}}
{{- define "rclone-sync.podAnnotations" -}}
{{- with .Values.podAnnotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Security context applied at the pod level for Rclone Sync.
*/}}
{{- define "rclone-sync.podSecurityContext" -}}
{{- with .Values.podSecurityContext -}}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Security context applied at the Rclone Sync container level.
*/}}
{{- define "rclone-sync.containerSecurityContext" -}}
{{- with .Values.containerSecurityContext -}}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Container images used for Rclone Sync.
*/}}
{{- define "rclone-sync.imageRegistry" -}}
{{- .Values.image.rclone.registry | default "docker.io" | toString }}
{{- end }}

{{- define "rclone-sync.imageRepository" -}}
{{- .Values.image.rclone.repository | default "rclone/rclone" | toString }}
{{- end }}

{{- define "rclone-sync.imageTag" -}}
{{- .Values.image.rclone.tag | default .Chart.AppVersion | toString }}
{{- end }}

{{- define "rclone-sync.imagePullPolicy" -}}
{{- .Values.image.rclone.pullPolicy | default "IfNotPresent" | toString }}
{{- end }}

{{/*
Credentials used to securely authenticate and authorise the pulling of container images from private registries.
*/}}
{{- define "rclone-sync.imagePullSecrets" -}}
{{- with .Values.imagePullSecrets -}}
imagePullSecrets:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Service account configurations for Rclone Sync pods.
*/}}
{{- define "rclone-sync.serviceAccountCreate" -}}
{{- .Values.serviceAccount.create }}
{{- end }}

{{- define "rclone-sync.serviceAccountName" -}}
{{- $default := ternary (printf "%s-rclone-sync" .Release.Name) "default" .Values.serviceAccount.create }}
{{- .Values.serviceAccount.name | default $default | toString }}
{{- end }}

{{- define "rclone-sync.serviceAccountAnnotations" -}}
{{- with .Values.serviceAccount.annotations -}}
annotations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The node labels a node must have for Rclone Sync pods to be scheduled onto it.
*/}}
{{- define "rclone-sync.nodeSelector" -}}
{{- with .Values.nodeSelector -}}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The tolerations that allow Rclone Sync pods to be scheduled onto tainted nodes.
*/}}
{{- define "rclone-sync.tolerations" -}}
{{- with .Values.tolerations -}}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
The scheduling constraints applied to Rclone Sync pods.
*/}}
{{- define "rclone-sync.affinity" -}}
{{- with .Values.affinity -}}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Additional environment variables to be set on the Rclone container.
*/}}
{{- define "rclone-sync.extraEnv" -}}
{{- with .Values.extraEnv -}}
env:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Additional volumes to be added to Rclone Sync pods.
*/}}
{{- define "rclone-sync.extraVolumes" -}}
{{- with .Values.extraVolumes -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
Additional volume mounts to be added to the Rclone container.
*/}}
{{- define "rclone-sync.extraVolumeMounts" -}}
{{- with .Values.extraVolumeMounts -}}
{{- toYaml . }}
{{- end }}
{{- end }}

{{/*
Notification configurations.
*/}}
{{- define "rclone-sync.notificationsAppriseUrl" -}}
{{- .Values.notifications.apprise.url | toString | trimSuffix "/" }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseKey" -}}
{{- .Values.notifications.apprise.key | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseServices" -}}
{{- join "\n" (.Values.notifications.apprise.services | default list) }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseTag" -}}
{{- .Values.notifications.apprise.tag | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseStates" -}}
{{- join " " (.Values.notifications.apprise.states | default (list "finish" "fail")) }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseSendLogs" -}}
{{- .Values.notifications.apprise.sendLogs | default "true" | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseFormat" -}}
{{- .Values.notifications.apprise.format | default "text" | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseFinishTitle" -}}
{{- .Values.notifications.apprise.finish.title | default "Rclone Sync [${JOB}] finished" | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseFinishBody" -}}
{{- .Values.notifications.apprise.finish.body | default "Job completed successfully." | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseFailTitle" -}}
{{- .Values.notifications.apprise.fail.title | default "Rclone Sync [${JOB}] FAILED" | toString }}
{{- end }}

{{- define "rclone-sync.notificationsAppriseFailBody" -}}
{{- .Values.notifications.apprise.fail.body | default "Job failed. Check logs." | toString }}
{{- end }}

{{- define "rclone-sync.notificationsEnabled" -}}
{{- ne (include "rclone-sync.notificationsAppriseUrl" .) "" }}
{{- end }}

{{/*
Rclone configurations.
*/}}
{{- define "rclone-sync.existingSecret" -}}
{{- .Values.rclone.existingSecret | toString }}
{{- end }}

{{- define "rclone-sync.existingConfigSecret" -}}
{{- .Values.rclone.existingConfigSecret | toString }}
{{- end }}

{{- define "rclone-sync.timezone" -}}
{{- .Values.rclone.timezone | default "UTC" | toString }}
{{- end }}

{{/*
Global configurations applied to all jobs unless overridden per job.
*/}}
{{- define "rclone-sync.globalTransfers" -}}
{{- .Values.rclone.global.transfers | toString }}
{{- end }}

{{- define "rclone-sync.globalCheckers" -}}
{{- .Values.rclone.global.checkers | toString }}
{{- end }}

{{- define "rclone-sync.globalBandwidthLimit" -}}
{{- .Values.rclone.global.bandwidthLimit | toString }}
{{- end }}

{{- define "rclone-sync.globalMaxDelete" -}}
{{- .Values.rclone.global.maxDelete | default "1000" | toString }}
{{- end }}

{{- define "rclone-sync.globalRetentionDays" -}}
{{- .Values.rclone.global.retentionDays | default "30" | toString }}
{{- end }}

{{- define "rclone-sync.globalLogLevel" -}}
{{- .Values.rclone.global.logLevel | default "INFO" | toString }}
{{- end }}

{{- define "rclone-sync.globalStatsInterval" -}}
{{- .Values.rclone.global.statsInterval | default "1m" | toString }}
{{- end }}

{{- define "rclone-sync.globalBackoffLimit" -}}
{{- .Values.rclone.global.backoffLimit | default "0" | toString }}
{{- end }}

{{- define "rclone-sync.globalActiveDeadlineSeconds" -}}
{{- .Values.rclone.global.activeDeadlineSeconds | toString }}
{{- end }}

{{- define "rclone-sync.globalSuccessfulJobsHistoryLimit" -}}
{{- .Values.rclone.global.successfulJobsHistoryLimit | default "3" | toString }}
{{- end }}

{{- define "rclone-sync.globalFailedJobsHistoryLimit" -}}
{{- .Values.rclone.global.failedJobsHistoryLimit | default "3" | toString }}
{{- end }}

{{/*
A map of remotes that jobs read from and write to.
Each helper takes a dict with the keys "context", "name", and "remote".
*/}}
{{- define "rclone-sync.remoteEnvPrefix" -}}
{{- printf "RCLONE_CONFIG_%s" (include "rclone-sync.remoteName" . | upper) }}
{{- end }}

{{- define "rclone-sync.remoteName" -}}
{{- regexReplaceAll "[^A-Za-z0-9_]" .name "_" }}
{{- end }}

{{- define "rclone-sync.remoteReference" -}}
{{- $parts := splitList ":" .reference -}}
{{- $name := first $parts -}}
{{- if hasKey .context.Values.rclone.remotes $name -}}
{{- $name = include "rclone-sync.remoteName" (dict "name" $name) -}}
{{- end -}}
{{- join ":" (concat (list $name) (rest $parts)) }}
{{- end }}

{{- define "rclone-sync.remoteType" -}}
{{- .remote.type | default "s3" | toString }}
{{- end }}

{{- define "rclone-sync.remoteProvider" -}}
{{- .remote.provider | default "Other" | toString }}
{{- end }}

{{- define "rclone-sync.remoteEndpoint" -}}
{{- $endpoint := .remote.endpoint | default "" | toString -}}
{{- if or (contains "://" $endpoint) (eq $endpoint "") -}}
{{- $endpoint }}
{{- else -}}
{{- printf "%s://%s" (ternary "http" "https" (eq (include "rclone-sync.remoteSsl" .) "false")) $endpoint }}
{{- end }}
{{- end }}

{{- define "rclone-sync.remoteSsl" -}}
{{- .remote.ssl | default "true" | toString }}
{{- end }}

{{- define "rclone-sync.remoteRegion" -}}
{{- .remote.region | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remoteAccessKeyId" -}}
{{- .remote.accessKeyId | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remoteSecretAccessKey" -}}
{{- .remote.secretAccessKey | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remoteBucketLookup" -}}
{{- .remote.bucketLookup | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remoteForcePathStyle" -}}
{{- $lookup := include "rclone-sync.remoteBucketLookup" . -}}
{{- if eq $lookup "path" -}}
true
{{- else if eq $lookup "dns" -}}
false
{{- end }}
{{- end }}

{{- define "rclone-sync.remoteRemote" -}}
{{- include "rclone-sync.remoteReference" (dict "context" .context "reference" (.remote.remote | default "" | toString)) }}
{{- end }}

{{- define "rclone-sync.remotePassword" -}}
{{- .remote.password | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remotePassword2" -}}
{{- .remote.password2 | default "" | toString }}
{{- end }}

{{- define "rclone-sync.remoteFilenameEncryption" -}}
{{- .remote.filenameEncryption | default "standard" | toString }}
{{- end }}

{{- define "rclone-sync.remoteDirectoryNameEncryption" -}}
{{- .remote.directoryNameEncryption | default "true" | toString }}
{{- end }}

{{/*
A map of jobs that each generate a dedicated CronJob with their own schedule.
Each helper takes a dict with the keys "context", "name", and "job".
*/}}
{{- define "rclone-sync.jobOperation" -}}
{{- .job.operation | default "sync" | toString }}
{{- end }}

{{- define "rclone-sync.jobSchedule" -}}
{{- .job.schedule | default "0 3 * * *" | toString }}
{{- end }}

{{- define "rclone-sync.jobSuspend" -}}
{{- dig "suspend" false .job | toString }}
{{- end }}

{{- define "rclone-sync.jobLayout" -}}
{{- $layout := .job.layout | default "backup" | toString -}}
{{- if not (has $layout (list "backup" "plain")) -}}
{{- fail (printf "rclone.jobs.%s.layout must be \"backup\" or \"plain\"" .name) -}}
{{- end -}}
{{- $layout }}
{{- end }}

{{- define "rclone-sync.jobSourceRemote" -}}
{{- include "rclone-sync.remoteReference" (dict "context" .context "reference" (dig "source" "remote" "" .job | toString)) }}
{{- end }}

{{- define "rclone-sync.jobSourcePath" -}}
{{- dig "source" "path" "" .job | toString | trimSuffix "/" }}
{{- end }}

{{- define "rclone-sync.jobDestinationRemote" -}}
{{- include "rclone-sync.remoteReference" (dict "context" .context "reference" (dig "destination" "remote" "" .job | toString)) }}
{{- end }}

{{- define "rclone-sync.jobDestinationPath" -}}
{{- dig "destination" "path" "" .job | toString | trimSuffix "/" }}
{{- end }}

{{- define "rclone-sync.jobInclude" -}}
{{- join "\n" (.job.include | default list) }}
{{- end }}

{{- define "rclone-sync.jobExclude" -}}
{{- join "\n" (.job.exclude | default list) }}
{{- end }}

{{- define "rclone-sync.jobArchiveEnabled" -}}
{{- dig "archive" "enabled" true .job | toString }}
{{- end }}

{{- define "rclone-sync.jobCheckEnabled" -}}
{{- dig "check" "enabled" false .job | toString }}
{{- end }}

{{- define "rclone-sync.jobCheckSchedule" -}}
{{- dig "check" "schedule" "0 6 * * 0" .job | toString }}
{{- end }}

{{- define "rclone-sync.jobCheckCheckers" -}}
{{- dig "check" "checkers" "" .job | default (include "rclone-sync.jobCheckers" .) | toString }}
{{- end }}

{{- define "rclone-sync.jobCheckMinAge" -}}
{{- dig "check" "minAge" "24h" .job | toString }}
{{- end }}

{{- define "rclone-sync.jobTransfers" -}}
{{- .job.transfers | default (include "rclone-sync.globalTransfers" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobCheckers" -}}
{{- .job.checkers | default (include "rclone-sync.globalCheckers" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobBandwidthLimit" -}}
{{- .job.bandwidthLimit | default (include "rclone-sync.globalBandwidthLimit" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobMaxDelete" -}}
{{- .job.maxDelete | default (include "rclone-sync.globalMaxDelete" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobRetentionDays" -}}
{{- dig "archive" "retentionDays" "" .job | default (include "rclone-sync.globalRetentionDays" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobLogLevel" -}}
{{- .job.logLevel | default (include "rclone-sync.globalLogLevel" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobStatsInterval" -}}
{{- .job.statsInterval | default (include "rclone-sync.globalStatsInterval" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobBackoffLimit" -}}
{{- .job.backoffLimit | default (include "rclone-sync.globalBackoffLimit" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobActiveDeadlineSeconds" -}}
{{- .job.activeDeadlineSeconds | default (include "rclone-sync.globalActiveDeadlineSeconds" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobSuccessfulJobsHistoryLimit" -}}
{{- .job.successfulJobsHistoryLimit | default (include "rclone-sync.globalSuccessfulJobsHistoryLimit" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobFailedJobsHistoryLimit" -}}
{{- .job.failedJobsHistoryLimit | default (include "rclone-sync.globalFailedJobsHistoryLimit" .context) | toString }}
{{- end }}

{{- define "rclone-sync.jobExtraArgs" -}}
{{- join "\n" (.job.extraArgs | default list) }}
{{- end }}

{{/*
Resource requirements and limits for Rclone Sync containers.
*/}}
{{- define "rclone-sync.resources" -}}
resources:
  {{- toYaml .Values.resources.rclone | nindent 2 }}
{{- end }}
