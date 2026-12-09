#!/bin/bash
set -euo pipefail

SA="system:serviceaccount:payments-prod:deploy-bot"

[ "$(kubectl auth can-i create deployments --as="$SA" -n payments-prod)" = "yes" ]
[ "$(kubectl auth can-i delete deployments --as="$SA" -n payments-prod)" = "yes" ]
[ "$(kubectl auth can-i delete pods --as="$SA" -n payments-prod)" = "yes" ]
