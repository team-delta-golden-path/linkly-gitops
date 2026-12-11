{{- define "service.labels" -}}
app.kubernetes.io/name: {{ .Values.service }}
team: {{ .Values.team }}
service: {{ .Values.service }}
environment: {{ .Values.environment }}
cost-centre: {{ .Values.costCentre }}
{{- end }}

{{- define "service.selectorLabels" -}}
app.kubernetes.io/name: {{ .Values.service }}
{{- end }}