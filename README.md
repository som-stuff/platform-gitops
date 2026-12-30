# Platform GitOps

Global multi-project GitOps repository for the local Kubernetes cluster. Argo CD
uses an app-of-apps pattern: one root `Application` watches `argocd/applications/`
and creates an Argo CD `Application` for every project/environment committed here.

## Repository layout

```
.
├── argocd/
│   ├── projects/platform.yaml         # Shared AppProject for all projects
│   └── applications/
│       ├── task-api-dev.yaml          # One Application per project + env
│       └── task-api-prod.yaml
├── bootstrap/
│   ├── install-argocd.sh              # Install Argo CD (one time)
│   ├── root-app.yaml                  # App-of-apps root Application
│   └── bootstrap-gitops.sh            # Apply AppProject + root Application
├── projects/
│   └── task-api/
│       └── chart/
│           ├── Chart.yaml
│           ├── values.yaml            # Shared defaults
│           ├── values-dev.yaml        # Dev overrides / image tag
│           ├── values-prod.yaml       # Prod overrides / image tag
│           └── templates/
├── scripts/
│   └── update-image-tag.sh            # yq-based image tag updater
└── Makefile
```

## How it works

1. An application repo builds and pushes a container image (for `task-api`:
   `ghcr.io/som-stuff/task-api`).
2. Its image tag is updated in `projects/<project>/chart/values-<env>.yaml` and
   committed to this repository.
3. Argo CD's `task-api-dev` / `task-api-prod` Applications reconcile the Helm
   chart against the local cluster.
4. `platform-root` watches `argocd/applications/` - adding a new YAML file there
   registers a new application automatically, with no manual Argo CD changes.

## Bootstrap (already installed locally)

```bash
make install-argocd     # only if Argo CD is not installed yet
make apply-gitops       # applies platform AppProject + platform-root Application
```

Watch all applications:

```bash
kubectl -n argocd get applications
kubectl -n task-api-dev get pods,svc,ingress
kubectl -n task-api-prod get pods,svc,ingress
```

## Deploy task-api locally

The task-api image is published at:

```text
ghcr.io/som-stuff/task-api:e73fe9e
```

If the GHCR package is private, create an image pull secret named
`ghcr-pull` in each environment namespace and reference it from
`imagePullSecrets` in the chart values. If the package is public, no secret is
required.

Endpoints (via the nginx ingress controller on this cluster):

- dev: `http://dev.task-api.example.com/tasks/1`
- prod: `http://task-api.example.com/tasks/1`

For local access without DNS:

```bash
curl -H 'Host: dev.task-api.example.com' http://172.18.0.6/tasks/1
```

## Adding a new project

1. Create `projects/<name>/chart/` with a Helm chart and `values-dev.yaml` /
   `values-prod.yaml` value files.
2. Add `argocd/applications/<name>-dev.yaml` (and `-prod.yaml`) pointing at
   `projects/<name>/chart` and the destination namespace `<name>-dev`.
3. Commit and push. `platform-root` creates the new Argo CD Applications and
   Argo CD deploys them automatically.
4. Update image tags with:

   ```bash
   make update-dev  PROJECT=task-api TAG=<git-sha>
   ```

## Updating the task-api image

```bash
make update-dev TAG=<git-sha>    # task-api dev
make update-prod TAG=<git-sha>   # task-api prod (promote deliberately)
git commit -am "chore(task-api): deploy <git-sha> to dev"
git push
```

## Local verification

```bash
make helm-lint
make helm-dev
make helm-prod
```
