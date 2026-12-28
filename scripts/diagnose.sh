#!/usr/bin/env bash
set -eu
ns=${1:-devops-test}
k=(kubectl -n "$ns")
"${k[@]}" get deploy,rs,pods,svc,endpointslices,pdb,hpa,networkpolicy -o wide
"${k[@]}" get events --sort-by=.metadata.creationTimestamp | tail -40
"${k[@]}" describe pods
for pod in $("${k[@]}" get pod -o name); do
  "${k[@]}" logs "$pod" --all-containers --tail=30 || true
  "${k[@]}" logs "$pod" --previous --tail=30 2>/dev/null || true
done
