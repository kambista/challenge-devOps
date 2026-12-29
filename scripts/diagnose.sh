#!/usr/bin/env bash
set -eu
target=${1:?qa o production}
case $target in qa|production) ;; *) exit 2 ;; esac
k=(kubectl --context "kind-${CLUSTER:-kambista}" -n "reports-$target")
"${k[@]}" get deployment,statefulset,rs,pod,svc,pvc,endpointslices -o wide
"${k[@]}" get events --sort-by=.metadata.creationTimestamp
for pod in $("${k[@]}" get pods -o name); do
  "${k[@]}" logs "$pod" --tail=30 --pod-running-timeout=5s || true
  "${k[@]}" logs "$pod" --previous --tail=20 --pod-running-timeout=5s 2>/dev/null || true
done
