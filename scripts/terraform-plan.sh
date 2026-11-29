#!/usr/bin/env bash
set -euo pipefail
case "$TARGET" in dev|test|prod) ;; *) exit 2;; esac
: "${STATE_BUCKET:?Missing state bucket}"
: "${TF_VAR_image:?Missing image URI}"
: "${TF_VAR_app_secret:?Missing secret ARN}"
cd "environments/$TARGET"
terraform init -input=false -backend-config=backend.hcl.example -backend-config="bucket=$STATE_BUCKET"
terraform validate
terraform plan -input=false -out=tfplan
terraform show -no-color tfplan > plan.txt
