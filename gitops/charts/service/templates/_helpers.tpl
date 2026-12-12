{{- define "service.labels" -}}
app.kubernetes.io/name: {{ required "service is required" .Values.service }}
team: {{ required "team is required" .Values.team }}
service: {{ .Values.service }}
environment: {{ required "environment is required" .Values.environment }}
cost-centre: {{ required "costCentre is required" .Values.costCentre }}
{{- end }}

{{- define "service.selectorLabels" -}}
app.kubernetes.io/name: {{ .Values.service }}
{{- end }}