PROJECT ?= task-api
CHART_DIR := projects/task-api/chart

.PHONY: help helm-lint helm-template helm-dev helm-prod install-argocd apply-gitops update-dev update-prod

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'

helm-lint: ## Lint all project charts
	@for chart in projects/*/chart; do echo "==> $$chart"; helm lint "$$chart"; done

helm-template: ## Render task-api with default values
	helm template task-api $(CHART_DIR)

helm-dev: ## Render task-api with dev values
	helm template task-api $(CHART_DIR) -f $(CHART_DIR)/values-dev.yaml

helm-prod: ## Render task-api with prod values
	helm template task-api $(CHART_DIR) -f $(CHART_DIR)/values-prod.yaml

install-argocd: ## Install Argo CD into the current cluster
	./bootstrap/install-argocd.sh

apply-gitops: ## Apply the platform AppProject and root Application
	./bootstrap/bootstrap-gitops.sh

update-dev: ## Update dev image tag: make update-dev PROJECT=task-api TAG=abc1234
	./scripts/update-image-tag.sh $(PROJECT) dev "$(TAG)"

update-prod: ## Update prod image tag: make update-prod PROJECT=task-api TAG=abc1234
	./scripts/update-image-tag.sh $(PROJECT) prod "$(TAG)"
