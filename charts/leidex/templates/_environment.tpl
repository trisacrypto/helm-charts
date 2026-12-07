{{/*
Compute the CORS allowed origins: the explicit list if provided, otherwise the origin.
Renders an empty string if neither is set so that LEIDex falls back to its own default.
*/}}
{{- define "leidex.allowedOrigins" -}}
{{- if .Values.leidex.allowedOrigins -}}
{{ join "," .Values.leidex.allowedOrigins }}
{{- else -}}
{{ .Values.leidex.origin }}
{{- end -}}
{{- end -}}

{{/*
If the telemetry service addr isn't specified, compute it from the origin
*/}}
{{- define "leidex.serviceAddr" -}}
{{- if .Values.leidex.telemetry.serviceAddr -}}
{{ .Values.leidex.telemetry.serviceAddr }}
{{- else -}}
{{ include "leidex.host" . }}
{{- end -}}
{{- end -}}

{{/*
LEIDex is primarily configured through the environment, which is defined by the
following template and rendered from the configuration values provided by the user.
Optional variables are omitted when empty so that LEIDex uses its own defaults.
*/}}
{{- define "leidex.environment" -}}
env:
  - name: LEIDEX_MAINTENANCE
    value: {{ .Values.leidex.maintenance | quote }}
  - name: LEIDEX_MODE
    value: {{ .Values.leidex.mode | quote }}
  - name: LEIDEX_LOG_LEVEL
    value: {{ .Values.leidex.logLevel | quote }}
  - name: LEIDEX_CONSOLE_LOG
    value: {{ .Values.leidex.consoleLog | quote }}
  - name: LEIDEX_BIND_ADDR
    value: ":{{ .Values.service.port }}"
  {{- with (include "leidex.allowedOrigins" .) }}
  - name: LEIDEX_ALLOWED_ORIGINS
    value: {{ . | quote }}
  {{- end }}
  - name: LEIDEX_TELEMETRY_ENABLED
    value: {{ .Values.leidex.telemetry.enabled | quote }}
  {{- with .Values.leidex.telemetry.serviceName }}
  - name: OTEL_SERVICE_NAME
    value: {{ . | quote }}
  {{- end }}
  {{- with (include "leidex.serviceAddr" .) }}
  - name: GIMLET_OTEL_SERVICE_ADDR
    value: {{ . | quote }}
  {{- end }}
{{- end -}}
