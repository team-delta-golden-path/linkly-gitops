# linkly-gitops
What Argo CD deploys: Helm values for every Linkly service and environment. Changes here go live automatically.

## Monitoring

Every service gets these from the shared chart automatically. Turn them off with `monitoring.enabled: false` in the service's values.

- **Dashboard:** requests per second, 5xx errors, p95 latency and pods up, for that service only.
  Link: `https://grafana.<environment>.delta.tm-ibrahimali.com/d/<service>-<environment>`, e.g. `/d/demo-svc-dev`.
  Until Grafana has a public address: `kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80`, then open `http://localhost:3000/d/demo-svc-dev`.
- **Alert:** `ServiceDown` fires when the service has had no ready pods for 5 minutes. It carries the service's team and name.
  Alerts go to Alertmanager in kube-prometheus-stack (`monitoring` namespace).


## Promote to prod

Actions → **Promote to prod** → **Run workflow** → type the service name (e.g. `demo-svc`).
It opens a PR copying the image digest tested in dev into `prod/<service>/values.yaml`. One approval, merge, and prod runs the same image.
