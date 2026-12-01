{{/*
Expand the name of the chart.
*/}}
{{- define "gotosocial.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "gotosocial.fullname" -}}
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
{{- define "gotosocial.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "gotosocial.labels" -}}
helm.sh/chart: {{ include "gotosocial.chart" . }}
{{ include "gotosocial.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "gotosocial.selectorLabels" -}}
app.kubernetes.io/name: {{ include "gotosocial.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Whether the Secret has any data to render
*/}}
{{- define "gotosocial.secretEnabled" -}}
{{- $values := list
  (include "gotosocial.dbPassword" .)
  (include "gotosocial.dbConnectionString" .)
  (include "gotosocial.s3AccessKeyId" .)
  (include "gotosocial.s3SecretAccessKey" .)
  (include "gotosocial.smtpUser" .)
  (include "gotosocial.smtpPassword" .)
  (include "gotosocial.oidcClientSecret" .)
-}}
{{- gt (len (compact $values)) 0 }}
{{- end }}

{{/*
Whether the Secret holding certificate files has any data to render
*/}}
{{- define "gotosocial.filesSecretEnabled" -}}
{{- or (eq (include "gotosocial.tlsEnabled" .) "true") (ne (include "gotosocial.dbSslCaCert" .) "") }}
{{- end }}

{{/*
Volume mounts for the storage volumes and certificate files
*/}}
{{- define "gotosocial.volumeMounts" -}}
{{- $dataPersistence := eq (include "gotosocial.dataPersistence" .) "true" -}}
{{- $dataSubPath := include "gotosocial.dataSubPath" . -}}
{{- $cachePersistence := eq (include "gotosocial.cachePersistence" .) "true" -}}
{{- $cacheSubPath := include "gotosocial.cacheSubPath" . -}}
volumeMounts:
  {{- if $dataPersistence }}
  - name: {{ .Release.Name }}-gotosocial-data
    mountPath: {{ include "gotosocial.dataMountPath" . | quote }}
    {{- if $dataSubPath }}
    subPath: {{ $dataSubPath | quote }}
    {{- end }}
  {{- end }}
  - name: {{ .Release.Name }}-gotosocial-cache
    mountPath: {{ include "gotosocial.cacheMountPath" . | quote }}
    {{- if and $cachePersistence $cacheSubPath }}
    subPath: {{ $cacheSubPath | quote }}
    {{- end }}
  {{- if eq (include "gotosocial.tlsEnabled" .) "true" }}
  - name: {{ .Release.Name }}-gotosocial-tls
    mountPath: {{ include "gotosocial.tlsCertPath" . | dir | quote }}
    readOnly: true
  {{- end }}
  {{- with include "gotosocial.dbSslCaCertPath" . }}
  - name: {{ $.Release.Name }}-gotosocial-db-ca
    mountPath: {{ dir . | quote }}
    readOnly: true
  {{- end }}
  {{- with include "gotosocial.extraVolumeMounts" . }}
  {{- . | nindent 2 }}
  {{- end }}
{{- end }}

{{/*
Volumes for the storage volumes and certificate files
*/}}
{{- define "gotosocial.volumes" -}}
volumes:
  {{- if eq (include "gotosocial.dataPersistence" .) "true" }}
  - name: {{ .Release.Name }}-gotosocial-data
    persistentVolumeClaim:
      claimName: {{ .Release.Name }}-gotosocial-data-pvc
  {{- end }}
  - name: {{ .Release.Name }}-gotosocial-cache
    {{- if eq (include "gotosocial.cachePersistence" .) "true" }}
    persistentVolumeClaim:
      claimName: {{ .Release.Name }}-gotosocial-cache-pvc
    {{- else }}
    emptyDir: {}
    {{- end }}
  {{- if eq (include "gotosocial.tlsEnabled" .) "true" }}
  - name: {{ .Release.Name }}-gotosocial-tls
    secret:
      secretName: {{ .Release.Name }}-gotosocial-files-secret
      items:
        - key: tls.crt
          path: tls.crt
        - key: tls.key
          path: tls.key
  {{- end }}
  {{- if include "gotosocial.dbSslCaCert" . }}
  - name: {{ .Release.Name }}-gotosocial-db-ca
    secret:
      secretName: {{ .Release.Name }}-gotosocial-files-secret
      items:
        - key: ca.crt
          path: ca.crt
  {{- end }}
  {{- with include "gotosocial.extraVolumes" . }}
  {{- . | nindent 2 }}
  {{- end }}
{{- end }}

{{/*
Startup probe for the GoToSocial container
*/}}
{{- define "gotosocial.startupProbe" -}}
{{- $enabled := .Values.probes.gotosocial.startup.enabled -}}
{{- $spec := .Values.probes.gotosocial.startup.spec -}}
{{- if and $enabled $spec -}}
startupProbe:
  {{- toYaml $spec | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Liveness probe for the GoToSocial container
*/}}
{{- define "gotosocial.livenessProbe" -}}
{{- $enabled := .Values.probes.gotosocial.liveness.enabled -}}
{{- $spec := .Values.probes.gotosocial.liveness.spec -}}
{{- if $enabled -}}
livenessProbe:
  {{- if $spec }}
  {{- toYaml $spec | nindent 2 }}
  {{- else }}
  httpGet:
    path: /livez
    port: http
    {{- if or (eq (include "gotosocial.tlsEnabled" .) "true") (eq (include "gotosocial.letsencryptEnabled" .) "true") }}
    scheme: HTTPS
    {{- end }}
  initialDelaySeconds: 10
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 3
  successThreshold: 1
  {{- end }}
{{- end }}
{{- end }}

{{/*
Readiness probe for the GoToSocial container
*/}}
{{- define "gotosocial.readinessProbe" -}}
{{- $enabled := .Values.probes.gotosocial.readiness.enabled -}}
{{- $spec := .Values.probes.gotosocial.readiness.spec -}}
{{- if $enabled -}}
readinessProbe:
  {{- if $spec }}
  {{- toYaml $spec | nindent 2 }}
  {{- else }}
  httpGet:
    path: /readyz
    port: http
    {{- if or (eq (include "gotosocial.tlsEnabled" .) "true") (eq (include "gotosocial.letsencryptEnabled" .) "true") }}
    scheme: HTTPS
    {{- end }}
  initialDelaySeconds: 10
  periodSeconds: 5
  timeoutSeconds: 5
  failureThreshold: 6
  successThreshold: 1
  {{- end }}
{{- end }}
{{- end }}

{{/*
Ingress annotations
*/}}
{{- define "gotosocial.ingressAnnotations" -}}
cert-manager.io/cluster-issuer: {{ include "gotosocial.clusterIssuer" . | quote }}
cert-manager.io/private-key-algorithm: "ECDSA"
nginx.ingress.kubernetes.io/affinity: "cookie"
nginx.ingress.kubernetes.io/affinity-mode: "persistent"
nginx.ingress.kubernetes.io/proxy-body-size: "100m"
nginx.ingress.kubernetes.io/session-cookie-expires: "172800"
nginx.ingress.kubernetes.io/session-cookie-max-age: "172800"
nginx.ingress.kubernetes.io/session-cookie-name: "route"
nginx.org/client-max-body-size: "100m"
{{- range .Values.ingress.customAnnotations }}
{{ printf "%s/%s" (.prefix | default "nginx.ingress.kubernetes.io") .name }}: {{ .value | quote }}
{{- end }}
{{- end }}

{{/*
HTTPRoute rule routed to GoToSocial unless it has its own backend or redirects the request
*/}}
{{- define "gotosocial.httpRouteRule" -}}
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
{{- $backendRef := dict "name" (printf "%s-gotosocial-svc" .context.Release.Name) "port" (int (include "gotosocial.servicePort" .context)) }}
{{- $_ := set $rule "backendRefs" (list $backendRef) }}
{{- end }}
{{- toYaml (list $rule) }}
{{- end }}
