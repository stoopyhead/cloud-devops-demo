# cloud-devops-demo

A small Python API that goes all the way from code to a running Kubernetes cluster on AWS:

**Terraform** builds the AWS infrastructure → **Docker** packages the app → **GitHub Actions** tests, builds and pushes the image to **Amazon ECR** → **Kubernetes (EKS)** runs it with health checks, rolling updates and autoscaling.

```
 git push ──► GitHub Actions ──► pytest + terraform validate
                    │
                    ├─► docker build ──► Amazon ECR (scanned, immutable tags)
                    │
                    └─► kubectl apply ──► Amazon EKS (VPC, 2 AZs, private nodes)
                                              └─ Deployment (2–5 pods, HPA)
                                              └─ Service (AWS Load Balancer)
```

## What's in here

| Path | What it does |
| --- | --- |
| `app/` | Flask API with `/`, `/healthz` and `/readyz`, plus pytest tests |
| `app/Dockerfile` | Multi-stage build, slim image, runs as a non-root user |
| `k8s/` | Namespace, Deployment (probes, resource limits, hardened security context), LoadBalancer Service, HorizontalPodAutoscaler |
| `terraform/` | VPC across 2 AZs, ECR repository, EKS cluster with a managed node group, GitHub OIDC role (no stored AWS keys) |
| `.github/workflows/ci-cd.yml` | Test → Terraform checks → build & push → deploy on every push to `main` |
| `scripts/local-kind.sh` | Runs the same app and manifests on a free local cluster |

## Design choices

- **OIDC instead of access keys:** GitHub gets short-lived AWS credentials, limited to the `main` branch of this repo.
- **Immutable image tags = git SHA:** every running pod traces back to an exact commit.
- **Zero-downtime deploys:** `maxUnavailable: 0` plus a readiness probe, so traffic only reaches pods that are ready.
- **Least privilege:** the CI role can push to one ECR repo and describe one cluster; pods run as non-root with a read-only filesystem.
- **Cost control:** one NAT gateway, `t3.small` nodes, ECR lifecycle policy keeps 10 images.

---

## Run it

### 1. Locally (free)

**Easiest:** on GitHub click **Code → Codespaces → Create codespace on main**. Docker, kind, kubectl and Terraform come pre-installed (see `.devcontainer/`).

Or on your own machine: needs Docker, [kind](https://kind.sigs.k8s.io/) and kubectl.

```bash
cd app && pip install -r requirements-dev.txt && pytest -q && cd ..
./scripts/local-kind.sh
kubectl port-forward svc/demo-api 8080:80 -n demo
curl localhost:8080
```

### 2. On AWS

> **Cost warning:** EKS + NAT gateway + 2 nodes cost roughly **$0.25–0.30 per hour**. Build it, test it, screenshot it, then run `terraform destroy` the same day.

Needs Terraform ≥ 1.6, AWS CLI logged in to your account, and this code pushed to your GitHub repo.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set github_repo to <your-user>/<your-repo>
terraform init
terraform plan
terraform apply                                 # ~15 minutes
terraform output
```

Then in GitHub → **Settings → Secrets and variables → Actions**, add a secret:

- `AWS_ROLE_ARN` = the `github_actions_role_arn` output

and on the **Variables** tab add:

- `DEPLOY_ENABLED` = `true`

Push to `main`. The pipeline tests, builds, pushes and deploys. Get the URL:

```bash
$(terraform output -raw kubeconfig_command)
kubectl get svc demo-api -n demo     # open the EXTERNAL-IP / hostname in a browser
```

Try it out:

```bash
kubectl get pods -n demo -o wide                # 2 pods across nodes
kubectl rollout history deployment/demo-api -n demo
kubectl rollout undo deployment/demo-api -n demo   # rollback
```

### 3. Tear down

```bash
kubectl delete -f k8s/          # removes the load balancer first
cd terraform && terraform destroy
```

## Ideas for next steps

- Add Prometheus + Grafana (kube-prometheus-stack Helm chart) for monitoring
- Package the manifests as a Helm chart
- Move Terraform state to S3 with DynamoDB locking
- Add Trivy image scanning to the pipeline
