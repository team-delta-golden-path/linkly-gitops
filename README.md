# Linkly GitOps

This repository defines which image and settings each Linkly service should use in dev and prod. You can review a deployment in Git and see exactly what changed.

## How it works

1. The platform writes a `values.yaml` file for each service and environment on `main`.
2. Argo CD watches the service folders. It combines each file with the shared Helm chart, a set of Kubernetes templates, and updates the cluster.

## What's inside

| Path | What it does |
| --- | --- |
| `dev/` | Holds development settings for each service. |
| `prod/` | Holds production settings for each service. |
| `gitops/charts/service/` | Defines how services run, receive traffic and report health. |
| `.github/workflows/` | Checks chart changes and opens production pull requests. |

## How to use it

- **Change a setting.** Edit the service file, such as `dev/link-preview/values.yaml`, and open a pull request against `main`.
- **Promote a release.** In GitHub Actions, run **Promote to prod** with the service name.
- **Restore an image.** Run **Roll back prod image** from `main` only. Use the 40-character commit ID of a healthy release from `linkly-platform`.

For either production action, review the infrastructure plan and get two approvals before merging. The plan can change billable AWS resources.

## Good to know

- The image digest identifies one exact build. Promotion uses the digest recorded in dev.
- After the first release, prod keeps its own settings. Add any new settings the release needs before promoting it.
- Argo CD corrects manual cluster changes. Make lasting changes in Git.

## Learn more

- [Promotion and rollback checks](docs/releases.md)
- [Dashboards and alerts](docs/monitoring.md)
- [Why each service has its own folder](https://github.com/team-delta-golden-path/linkly-golden-path/blob/main/docs/adrs/0005-gitops.md)
