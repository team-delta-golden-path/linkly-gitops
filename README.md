# linkly-gitops
What Argo CD deploys: Helm values for every Linkly service and environment. Changes here go live automatically.

## Monitoring

Every service gets these from the shared chart automatically. Turn them off with `monitoring.enabled: false` in the service's values.

- **Dashboard:** requests per second, 5xx errors, p95 latency and pods up, for that service only.
  Open `https://grafana.dev.delta.tm-ibrahimali.com/d/<service>-dev` or `https://grafana.delta.tm-ibrahimali.com/d/<service>-prod` and sign in with GitHub. You must be in our GitHub organisation. Tailscale is not needed. The link is also posted on the service request.
- **Alert:** `ServiceDown` fires when the service has had no ready pods for 5 minutes. It carries the service's team and name.
  Alerts go to Alertmanager in kube-prometheus-stack (`monitoring` namespace), which sends `ServiceDown` to Slack (`#all-linkly`).

## Promote to prod

Actions → **Promote to prod** → **Run workflow** → type the service name (e.g. `link-preview`).
Use it for a new service and for every new version after that. It opens a PR in `linkly-platform` with the exact image running in dev, and shows the prod plan. The PR needs 2 approvals from the `delta` team. After the merge, Terraform builds any new prod resources, and only if that passes, that image goes to prod. The service must answer on `/healthz` in dev, or the promotion stops.

- **Nothing new in dev:** the run changes nothing and opens no PR.
- **Dev moved on while the PR was open:** run it again. The same PR gets the newer image and needs approving again.
- **Roll back an image:** follow the [production rollback steps](#production-rollback).
- **Settings:** for a service already in prod, only the image is carried over. If a new version needs a setting you added to its `dev/` values, add it to its `prod/` values in a PR before you promote.
- **Resources:** these are copied from the service's dev file, so check the prod plan for resource changes, not only the image.

The workflow needs two repository secrets from the `linkly-platform-writer` GitHub App: `PLATFORM_WRITER_APP_CLIENT_ID` and `PLATFORM_WRITER_APP_PRIVATE_KEY`.


## Production rollback

Use **Actions → Roll back prod image** on main. Supply the service name and the full
40-character commit SHA on linkly-platform main from a known healthy prod release.
A commit on main alone does not prove a successful deployment.
Verify the digest was actually healthy, is still in ECR and works with today's schema.
Close competing promotions. Review the image-only platform diff and Terraform plan,
get two approvals and merge. Watch **Promote services (prod)** reconcile the digest.
Keep the dev values file in place. Never edit the prod digest directly in GitOps.
This does not restore infrastructure, data or settings.

### Optional Argo Rollouts gate

1. Apply the platform controller change first. Verify the controller is available,
   the Rollout CRD is Established and the service Application has PruneLast=true.
   Rehearse with a disposable service first. Allow capacity for both workloads
   during migration and one surge pod during updates.
2. In a separate PR change only `prod/<service>/values.yaml` to set
   `replicas: 2` (or more) and `rolloutEnabled: true`. Keep the healthy digest.
   The initial sync creates the stable baseline without a pause. Confirm it is
   Healthy and the old Deployment has been pruned before changing the image.
   To disable, reverse the flag in a separate sync on a healthy digest.
3. Future pod template updates pause at roughly half the replicas. No precise
   traffic split is guaranteed. A stalled update aborts after 180 seconds without
   progress outside the pause. A ready but faulty image requires manual abort.
   The pause has no timeout. Public health and request comments can reflect old
   pods. Check the new pod's image and test it directly before deciding.

With the production context verified and the kubectl Argo Rollouts plugin installed,
replace the example name and inspect the replica sets.

```bash
service=link-preview
ns="$service-prod"
kubectl argo rollouts get rollout "$service" -n "$ns"
kubectl get pods -n "$ns" -o 'custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image'
# Forward the new pod in a separate terminal and test /healthz and real behaviour.
# kubectl port-forward -n "$ns" pod/<new-pod> 18080:8080
```

If healthy, run `kubectl argo rollouts promote "$service" -n "$ns"`.
If faulty during the update, run `kubectl argo rollouts abort "$service" -n "$ns"`
and confirm stable pods are serving. After any abort, restore the stable digest
through the rollback PR above. For a completed release use the PR directly.
Inspect the resulting Rollout, promote if paused after verification, and confirm
the expected digest, Healthy/Synced status and public HTTPS response.
