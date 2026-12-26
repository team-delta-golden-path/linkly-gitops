# linkly-gitops
What Argo CD deploys: Helm values for every Linkly service and environment. Changes here go live automatically.

## Monitoring

Every service gets these from the shared chart automatically. Turn them off with `monitoring.enabled: false` in the service's values.

- **Dashboard:** requests per second, 5xx errors, p95 latency and pods up, for that service only.
  Grafana is internal only. With Tailscale on, point `kubectl` at the cluster (`aws eks update-kubeconfig --name linkly-eks-<environment> --region eu-west-2`), run `kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80`, then open `http://localhost:3000/d/<service>-<environment>`, e.g. `/d/demo-svc-dev`.
- **Alert:** `ServiceDown` fires when the service has had no ready pods for 5 minutes. It carries the service's team and name.
  Alerts go to Alertmanager in kube-prometheus-stack (`monitoring` namespace), which sends `ServiceDown` to Slack (`#all-linkly`).

## Promote to prod

Actions → **Promote to prod** → **Run workflow** → type the service name (e.g. `link-preview`).
Use it for a new service and for every new version after that. It opens a PR in `linkly-platform` with the exact image running in dev, and shows the prod plan. The PR needs 2 approvals from the `delta` team. After the merge, Terraform builds any new prod resources, and only if that passes, that image goes to prod. The service must answer on `/healthz` in dev, or the promotion stops.

- **Nothing new in dev:** the run changes nothing and opens no PR.
- **Dev moved on while the PR was open:** run it again. The same PR gets the newer image and needs approving again.
- **Roll back:** revert the promotion PR in `linkly-platform`. The revert needs 2 approvals too. Do not edit the image in `prod/` here, because the next promotion run puts the approved image back.
- **Settings:** for a service already in prod, only the image is carried over. If a new version needs a setting you added to its `dev/` values, add it to its `prod/` values in a PR before you promote.
- **Resources:** these are copied from the service's dev file, so check the prod plan for resource changes, not only the image.

The workflow needs two repository secrets from the `linkly-platform-writer` GitHub App: `PLATFORM_WRITER_APP_CLIENT_ID` and `PLATFORM_WRITER_APP_PRIVATE_KEY`.
