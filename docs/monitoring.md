# Dashboards and alerts

Open the dashboard link on the service request. Sign in with a GitHub account in `team-delta-golden-path`. The public Grafana routes work without Tailscale.

To find a dashboard directly, replace `<service>` with the service folder name.

| Environment | Dashboard address |
| --- | --- |
| Dev | `https://grafana.dev.delta.tm-ibrahimali.com/d/<service>-dev` |
| Prod | `https://grafana.delta.tm-ibrahimali.com/d/<service>-prod` |

The dashboard shows requests per second, server errors (5xx) per second, available pods and p95 latency. That last value is the response time that 95% of requests fall at or below.

Prometheus raises `ServiceDown` when the deployment has zero available replicas for five minutes. The alert includes the team and service name. Alertmanager in the `monitoring` namespace routes it to `#all-linkly` in Slack.

The chart enables both features by default. To remove the dashboard and alert rule for one environment, set `monitoring.enabled` to `false` in that service’s values file through a pull request. Kubernetes health checks continue to run.
