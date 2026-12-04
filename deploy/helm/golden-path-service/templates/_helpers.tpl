{{- define "golden-path-service.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "golden-path-service.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "golden-path-service.selectorLabels" -}}
app.kubernetes.io/name: {{ include "golden-path-service.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
