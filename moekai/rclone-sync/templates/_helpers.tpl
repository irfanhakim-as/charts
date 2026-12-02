{{/*
Expand the name of the chart.
*/}}
{{- define "rclone-sync.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "rclone-sync.fullname" -}}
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
{{- define "rclone-sync.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "rclone-sync.labels" -}}
helm.sh/chart: {{ include "rclone-sync.chart" . }}
{{ include "rclone-sync.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "rclone-sync.selectorLabels" -}}
app.kubernetes.io/name: {{ include "rclone-sync.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Whether the Secret has any data to render
*/}}
{{- define "rclone-sync.secretEnabled" -}}
{{- or (gt (len .Values.rclone.remotes) 0) (ne (include "rclone-sync.notificationsAppriseServices" .) "") }}
{{- end }}

{{/*
Volume mounts for the job script, the temporary directory, and the configuration file
*/}}
{{- define "rclone-sync.volumeMounts" -}}
volumeMounts:
  - name: {{ .Release.Name }}-rclone-sync-config
    mountPath: "/scripts"
    readOnly: true
  - name: {{ .Release.Name }}-rclone-sync-tmp
    mountPath: "/tmp"
  {{- if include "rclone-sync.existingConfigSecret" . }}
  - name: {{ .Release.Name }}-rclone-sync-rclone-conf
    mountPath: "/config/rclone"
    readOnly: true
  {{- end }}
  {{- with include "rclone-sync.extraVolumeMounts" . }}
  {{- . | nindent 2 }}
  {{- end }}
{{- end }}

{{/*
Volumes for the job script, the temporary directory, and the configuration file
*/}}
{{- define "rclone-sync.volumes" -}}
volumes:
  - name: {{ .Release.Name }}-rclone-sync-config
    configMap:
      name: {{ .Release.Name }}-rclone-sync-config
      defaultMode: 0555
  - name: {{ .Release.Name }}-rclone-sync-tmp
    emptyDir: {}
  {{- with include "rclone-sync.existingConfigSecret" . }}
  - name: {{ $.Release.Name }}-rclone-sync-rclone-conf
    secret:
      secretName: {{ . | quote }}
      items:
        - key: rclone.conf
          path: rclone.conf
  {{- end }}
  {{- with include "rclone-sync.extraVolumes" . }}
  {{- . | nindent 2 }}
  {{- end }}
{{- end }}

{{/*
Pod spec of a job, taking a dict with the keys "context", "name", "job", and "mode"
*/}}
{{- define "rclone-sync.podSpec" -}}
{{- $context := .context -}}
{{- $existingSecret := include "rclone-sync.existingSecret" $context -}}
serviceAccountName: {{ include "rclone-sync.serviceAccountName" $context }}
{{- with include "rclone-sync.imagePullSecrets" $context }}
{{- . | nindent 0 }}
{{- end }}
{{- with include "rclone-sync.podSecurityContext" $context }}
{{- . | nindent 0 }}
{{- end }}
{{- with include "rclone-sync.nodeSelector" $context }}
{{- . | nindent 0 }}
{{- end }}
{{- with include "rclone-sync.tolerations" $context }}
{{- . | nindent 0 }}
{{- end }}
{{- with include "rclone-sync.affinity" $context }}
{{- . | nindent 0 }}
{{- end }}
restartPolicy: Never
containers:
  - name: rclone-sync
    image: {{ printf "%s/%s:%s" (include "rclone-sync.imageRegistry" $context) (include "rclone-sync.imageRepository" $context) (include "rclone-sync.imageTag" $context) | quote }}
    imagePullPolicy: {{ include "rclone-sync.imagePullPolicy" $context | quote }}
    command: ["/bin/sh", "/scripts/run.sh", {{ .mode | quote }}]
    {{- with include "rclone-sync.containerSecurityContext" $context }}
    {{- . | nindent 4 }}
    {{- end }}
    {{- include "rclone-sync.resources" $context | nindent 4 }}
    envFrom:
      - configMapRef:
          name: {{ $context.Release.Name }}-rclone-sync-cm
      - configMapRef:
          name: {{ printf "%s-rclone-sync-%s-cm" $context.Release.Name .name }}
      {{- if eq (include "rclone-sync.secretEnabled" $context) "true" }}
      - secretRef:
          name: {{ $context.Release.Name }}-rclone-sync-secret
      {{- end }}
      {{- if $existingSecret }}
      - secretRef:
          name: {{ $existingSecret | quote }}
      {{- end }}
    {{- with include "rclone-sync.extraEnv" $context }}
    {{- . | nindent 4 }}
    {{- end }}
    {{- include "rclone-sync.volumeMounts" $context | nindent 4 }}
{{- include "rclone-sync.volumes" $context | nindent 0 }}
{{- end }}
