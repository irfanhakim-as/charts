{{/*
Expand the name of the chart.
*/}}
{{- define "flex.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "flex.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "flex.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "flex.labels" -}}
helm.sh/chart: {{ include "flex.chart" . }}
{{ include "flex.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "flex.selectorLabels" -}}
app.kubernetes.io/name: {{ include "flex.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Whether the Seerr Secret has any data to render
*/}}
{{- define "flex.seerrSecretEnabled" -}}
{{- $values := list
  (include "flex.seerrApiKey" .)
  (include "flex.seerrDbPassword" .)
-}}
{{- and .Values.seerr.enabled (gt (len (compact $values)) 0) }}
{{- end }}

{{/*
Whether the qBittorrent ConfigMap has any data to render
*/}}
{{- define "flex.jellyfinConfigEnabled" -}}
{{- $values := list
  (include "flex.jellyfinPublishedServerUrl" .)
-}}
{{- and .Values.jellyfin.enabled (gt (len (compact $values)) 0) }}
{{- end }}

{{/*
Whether the Plex ConfigMap has any data to render
*/}}
{{- define "flex.ersatztvConfigEnabled" -}}
{{- $values := list
  (include "flex.ersatztvAllowSharedPlexServers" .)
  (include "flex.ersatztvBaseUrl" .)
  (include "flex.ersatztvDisableVulkan" .)
  (include "flex.ersatztvJellyfinEnableStats" .)
  (include "flex.ersatztvJellyfinPageSize" .)
  (include "flex.ersatztvMaximumUploadMb" .)
-}}
{{- and .Values.ersatztv.enabled (gt (len (compact $values)) 0) }}
{{- end }}

{{/*
Whether the FlareSolverr Secret has any data to render
*/}}
{{- define "flex.flaresolverrSecretEnabled" -}}
{{- $values := list
  (include "flex.flaresolverrProxyPassword" .)
  (include "flex.flaresolverrProxyUsername" .)
-}}
{{- and .Values.flaresolverr.enabled (gt (len (compact $values)) 0) }}
{{- end }}

{{/*
Startup probe for a Flex container
*/}}
{{- define "flex.startupProbe" -}}
{{- $probe := index .context.Values.probes .name "startup" -}}
{{- if and $probe.enabled $probe.spec -}}
startupProbe:
  {{- toYaml $probe.spec | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Liveness probe for a Flex container
*/}}
{{- define "flex.livenessProbe" -}}
{{- $probe := index .context.Values.probes .name "liveness" -}}
{{- if $probe.enabled -}}
livenessProbe:
  {{- if $probe.spec }}
  {{- toYaml $probe.spec | nindent 2 }}
  {{- else }}
  httpGet:
    path: {{ .path }}
    port: {{ .port }}
  initialDelaySeconds: 10
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3
  successThreshold: 1
  {{- end }}
{{- end }}
{{- end }}

{{/*
Readiness probe for a Flex container
*/}}
{{- define "flex.readinessProbe" -}}
{{- $probe := index .context.Values.probes .name "readiness" -}}
{{- if $probe.enabled -}}
readinessProbe:
  {{- if $probe.spec }}
  {{- toYaml $probe.spec | nindent 2 }}
  {{- else }}
  httpGet:
    path: {{ .path }}
    port: {{ .port }}
  initialDelaySeconds: 10
  periodSeconds: 5
  timeoutSeconds: 5
  failureThreshold: 6
  successThreshold: 1
  {{- end }}
{{- end }}
{{- end }}

{{/*
HTTPRoute rule routed to the service unless it has its own backend or redirects the request
*/}}
{{- define "flex.httpRouteRule" -}}
{{- $rule := deepCopy .rule }}
{{- $redirect := false }}
{{- range $key := list "matches" "filters" }}
{{- if not (get $rule $key) }}
{{- $_ := unset $rule $key }}
{{- end }}
{{- end }}
{{- range $rule.filters }}
{{- if eq .type "RequestRedirect" }}
{{- $redirect = true }}
{{- end }}
{{- end }}
{{- if not (or $rule.backendRefs $redirect) }}
{{- $backendRef := dict "name" .service "port" (int .port) }}
{{- $_ := set $rule "backendRefs" (list $backendRef) }}
{{- end }}
{{- toYaml (list $rule) }}
{{- end }}
