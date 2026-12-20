#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

for module in ../modules/*/; do
  echo "==> ${module}"
  terraform-docs -c .terraform-docs.yml "${module}"
done
