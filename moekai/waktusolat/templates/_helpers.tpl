{{/*
Expand the name of the chart.
*/}}
{{- define "waktusolat.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "waktusolat.fullname" -}}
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
{{- define "waktusolat.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "waktusolat.labels" -}}
helm.sh/chart: {{ include "waktusolat.chart" . }}
{{ include "waktusolat.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "waktusolat.selectorLabels" -}}
app.kubernetes.io/name: {{ include "waktusolat.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "waktusolat.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "waktusolat.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
HTTPRoute rule routed to Waktu Solat unless it has its own backend or redirects the request
*/}}
{{- define "waktusolat.httpRouteRule" -}}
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
{{- $backendRef := dict "name" (printf "%s-waktusolat-svc" .context.Release.Name) "port" (int .port) }}
{{- $_ := set $rule "backendRefs" (list $backendRef) }}
{{- end }}
{{- toYaml (list $rule) }}
{{- end }}
