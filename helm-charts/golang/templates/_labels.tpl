{{/*
Common app labels
*/}}
{{- define "app.labels" -}}
helm.sh/chart: {{ include "app.version" . }}
{{ include "app.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.app.labels }}
{{- include "quote.object" . -}}
{{- end -}}
{{- end }}

{{/* Expanded full labels with global values */}}
{{- define "app.full.labels" -}}
{{ include "app.labels" . }}
app.kubernetes.io/component: {{ include "app.name" . }}
{{- with .Values.global.labels }}
{{- include "quote.object" . -}}
{{- end -}}
{{- end }}

{{/*
app selectorLabels
*/}}
{{- define "app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: {{ include "app.name" . }}
{{- end }}