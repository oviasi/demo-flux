
#!/usr/bin/env bash

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

section() {
    echo -e "\n${CYAN}========================================${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}========================================${NC}"
}

section "KUBERNETES CLUSTER HEALTH"
date
kubectl config current-context
minikube status
kubectl cluster-info

section "NODE STATUS"
kubectl get nodes -o wide

section "RESOURCE UTILIZATION"
kubectl top nodes
kubectl top pods -A --sort-by=memory

section "POD STATUS"
kubectl get pods -A

section "POTENTIALLY UNHEALTHY PODS"
kubectl get pods -A \
  --field-selector=status.phase!=Running,status.phase!=Succeeded

section "DEPLOYMENTS"
kubectl get deployments -A

section "FLUX CD STATUS"
flux check
flux get kustomizations -A
flux get helmreleases -A
flux get sources git -A

section "PLATFORM COMPONENTS"

for ns in flux-system cert-manager keda kyverno \
          trivy-system monitoring ingress-nginx \
          traefik demo-dev demo-prod
do
    if kubectl get namespace "$ns" >/dev/null 2>&1; then
        echo -e "\n${GREEN}Namespace: $ns${NC}"
        kubectl get pods -n "$ns"
    else
        echo -e "\nNamespace $ns not installed or inaccessible"
    fi
done

section "INGRESS STATUS"
kubectl get ingressclass
kubectl get ingress -A

section "CERTIFICATE STATUS"
kubectl get clusterissuers
kubectl get certificates -A

section "AUTOSCALING STATUS"
kubectl get scaledobjects -A
kubectl get hpa -A

section "STORAGE STATUS"
kubectl get storageclass
kubectl get pvc -A

section "SECURITY STATUS"
kubectl get clusterpolicies
kubectl get policyreports -A
kubectl get vulnerabilityreports -A

section "RECENT WARNING EVENTS"
kubectl get events -A \
  --field-selector type=Warning \
  --sort-by='.lastTimestamp' | tail -30

section "HEALTH CHECK COMPLETED"
date

