{{/*
Expand the name of the chart.
*/}}
{{- define "ordermanager.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "ordermanager.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "ordermanager.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
app.kubernetes.io/name: {{ include "ordermanager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "ordermanager.selectorLabels" -}}
app.kubernetes.io/name: {{ include "ordermanager.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Metadata annotations: .extra merged with the Argo CD sync-wave for .kind from .Values.syncWave.
Usage: include "ordermanager.annotations" (dict "root" . "kind" "deployment" "extra" .Values.someAnnotations)
*/}}
{{- define "ordermanager.annotations" -}}
{{- $annotations := dict -}}
{{- with .extra }}
{{- $annotations = merge $annotations (deepCopy .) -}}
{{- end }}
{{- $wave := get (.root.Values.syncWave | default dict) .kind -}}
{{- if not (or (kindIs "invalid" $wave) (eq (toString $wave) "")) }}
{{- $_ := set $annotations "argocd.argoproj.io/sync-wave" (toString $wave) -}}
{{- end }}
{{- if $annotations }}
{{- toYaml $annotations }}
{{- end }}
{{- end }}
