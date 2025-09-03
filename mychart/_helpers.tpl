
{{/* Generate Config Pull-Secret */}}
{{- define "imagePullSecret" }}
{{- with .Values.imageContentSources }}
{{- printf "{\"auths\":{\"%s\":{\"username\":\"%s\",\"password\":\"%s\",\"email\":\"%s\",\"auth\":\"%s\"}}}" .registry .username .password .email (printf "%s:%s" .username .password | b64enc) | b64enc }}
{{- end }}
{{- end }}`


{{/* Labels for Cluster Deployment */}}
{{- define "clusterdeploy0.labels" }}
  labels:
    cloud: 'vSphere'
    vendor: OpenShift
    hive.openshift.io/cluster-platform: vsphere
    cluster.open-cluster-management.io/clusterset: 'all-openshift-clusters'
{{- end }}


{{/* Labels for Managed Cluster*/}}
{{- define "managedcluster.labels" }}
  labels:
   cloud: vSphere
   name: {{ .Values.cluster.name }}
   vendor: OpenShift
   cluster.open-cluster-management.io/clusterset: 'all-openshift-clusters'
{{- end }}


{{/* Labels for Namespace  Annotation*/}}
{{- define "namespace.annotate" }}
  annotations:
   openshift.io/display-name: {{ .Values.cluster.name | quote }}
   cluster.open-cluster-management.io/managedCluster: {{ .Values.cluster.name | quote }}
   kubernetes.io/metadata.name: {{ .Values.cluster.name  | quote }}
   helm.sh/hook-weight: "350"
{{- end -}}


{{/* Generate basic labels */}}
{{- define "mychart.labels" }}
  labels:
    generator: helm
    date: {{ now | htmlDate }}
    chart: {{ .Chart.Name }}
    version: {{ .Chart.Version }}
{{- end }}

{{/* Generate basic APP labels */}}
{{- define "mychart.app" -}}
app_name: {{ .Chart.Name }}
app_version: "{{ .Chart.Version }}"
{{- end -}}

{{/*Expand the name of the chart.*/}}
{{- define "mychart.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "test_chart.fullname" -}}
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

{{/*Create chart name and version as used by the chart label.*/}}
{{- define "test_chart.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*Common labels*/}}
{{- define "test_chart.labels" -}}
helm.sh/chart: {{ include "test_chart.chart" . }}
{{ include "test_chart.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*Selector labels*/}}
{{- define "test_chart.selectorLabels" -}}
app.kubernetes.io/name: {{ include "test_chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*Create the name of the service account to use*/}}
{{- define "test_chart.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "test_chart.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
