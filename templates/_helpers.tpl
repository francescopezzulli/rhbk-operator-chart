{{/*
Chart name.
*/}}
{{- define "rhbk.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Fully qualified app name.
*/}}
{{- define "rhbk.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "rhbk.labels" -}}
helm.sh/chart: {{ include "rhbk.name" . }}-{{ .Chart.Version | replace "+" "_" }}
{{ include "rhbk.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "rhbk.selectorLabels" -}}
app.kubernetes.io/name: {{ include "rhbk.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Database labels
*/}}
{{- define "rhbk.db.labels" -}}
{{ include "rhbk.labels" . }}
app.kubernetes.io/component: database
{{- end }}

{{/*
Database selector labels
*/}}
{{- define "rhbk.db.selectorLabels" -}}
app: {{ include "rhbk.fullname" . }}-db
{{- end }}

{{/*
Database service name
*/}}
{{- define "rhbk.db.serviceName" -}}
{{- printf "%s-db" (include "rhbk.fullname" .) }}
{{- end }}

{{/*
Database secret name
*/}}
{{- define "rhbk.db.secretName" -}}
{{- printf "%s-db-secret" (include "rhbk.fullname" . ) }}
{{- end }}

{{/*
TLS secret name
*/}}
{{- define "rhbk.tls.secretName" -}}
{{- printf "%s-tls-secret" (include "rhbk.fullname" .) }}
{{- end }}

{{/*
Keycloak CR name
*/}}
{{- define "rhbk.keycloak.name" -}}
{{- include "rhbk.fullname" . }}
{{- end }}
