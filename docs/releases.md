# Production releases

Both actions open a pull request in `linkly-platform`. Use the service folder name, such as `link-preview`. Keep the dev values file in place for both actions.

## Promote to prod

1. Test the service in dev. Compare the running image with `image.digest` in `dev/<service>/values.yaml`. The workflow reads that file and checks the public dev endpoint at `/healthz`.
2. In GitHub Actions, choose **Promote to prod**, select **Run workflow** and enter the service name. Use the same action for first and later releases.
3. Review the proposed `terraform/services/prod/<service>.json` in `linkly-platform`. The workflow copies the dev service definition, sets the environment to prod and inserts the digest. Check resource changes and costs as well as the image.

If the proposed file already matches `main`, the run ends without a pull request. If dev changes during review, run again. The workflow reuses an open promotion request and replaces its branch when the proposal changes. Get fresh approvals after an update.

On first deployment, the platform copies dev values if the prod file is missing. Check for dev-specific settings before merging. Later releases keep the existing prod file. Add new settings to `prod/<service>/values.yaml` through a separate pull request first. The platform sets the approved digest and refreshes production database settings when `env.DB_HOST` is present.

## Roll back prod image

1. Check for competing promotions. Confirm the old image still exists in Amazon Elastic Container Registry (ECR) and works with the current database schema and settings.
2. In `linkly-platform`, find a healthy release on the direct history of `main` (follow the first parent of each merge). Copy its full 40-character lowercase commit ID. An application commit identifies a different repository.
3. In GitHub Actions, run **Roll back prod image** from `main` only. Enter the service name and commit ID as **revision**.
4. Check that only `image.digest` changes in the production service definition. If it already matches, the run ends without a pull request. This action leaves data and infrastructure settings in place.

## Review and verify

Review the Terraform plan for resource changes, deletions and costs. Get two approvals from the required platform review team before merging.

Watch [Promote services (prod)](https://github.com/team-delta-golden-path/linkly-platform/blob/main/.github/workflows/promote-service-prod.yml) after the dev infrastructure run succeeds. It looks for approved digests that differ from prod values. It applies the production plan before writing the image to Git. For a skipped release, check the pull request comment and run log. Retry from `main` after resolving the cause.

Confirm that Argo CD reports the service as synced and healthy. Compare the running digest with the approved one, then check the public HTTPS endpoint and [dashboard](monitoring.md).

## Workflow access

Both actions use the `linkly-platform-writer` GitHub App. Configure `PLATFORM_WRITER_APP_CLIENT_ID` and `PLATFORM_WRITER_APP_PRIVATE_KEY` as repository secrets in `linkly-gitops`.
