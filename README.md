# demo-flux
demo to test flux

## List the Exact Failed Checks on demo-nginx
Inspect the ConfigAuditReport for your demo-nginx ReplicaSet in demo-dev (or demo-prod) to see which specific KSV... rules failed (success is false):


```bash
kubectl get vulnerabilityreports,configauditreports -n demo-dev
kubectl get vulnerabilityreports,configauditreports -n demo-prod
```

```bash

ovidiu@LAPTOP-E76C1RER:~/demo-flux$ kubectl get configauditreport -n demo-dev -o jsonpath='{range .items[0].report.checks[?(@.success==false)]}{.checkID}{"\t"}{.severity}{"\t"}{.title}{"\n"}{end}'
AVD-KSV-0003    LOW     Default capabilities: some containers do not drop all
AVD-KSV-0118    HIGH    Default security context configured
AVD-KSV-0118    HIGH    Default security context configured
AVD-KSV-0012    MEDIUM  Runs as root user
AVD-KSV-0011    LOW     CPU not limited
AVD-KSV-0117    MEDIUM  Prevent binding to privileged ports
AVD-KSV-0018    LOW     Memory not limited
AVD-KSV-0020    LOW     Runs with UID <= 10000
AVD-KSV-0106    LOW     Container capabilities must only include NET_BIND_SERVICE
AVD-KSV-0015    LOW     CPU requests not specified
AVD-KSV-0016    LOW     Memory requests not specified
AVD-KSV-0104    MEDIUM  Seccomp policies disabled
AVD-KSV-0004    LOW     Default capabilities: some containers do not drop any
AVD-KSV-0021    LOW     Runs with GID <= 10000
AVD-KSV-0014    HIGH    Root file system is not read-only
AVD-KSV-0030    LOW     Runtime/Default Seccomp profile not set
AVD-KSV-0001    MEDIUM  Can elevate its own privileges

```


To monitor CPU and memory usage on Minikube, enable the built-in metrics-server add-on so kubectl top works, check node and pod usage across namespaces (including demo-dev, demo-prod, trivy-system, and cert-manager), and check the Docker container stats for the Minikube node itself from WSL.


```bash 

minikube addons enable metrics-server
kubectl get pods -n kube-system -l k8s-app=metrics-server
```

After about 30–60 seconds for metrics scraping to start, inspect node and pod CPU/memory consumption:

```bash 
kubectl top nodes
kubectl top pods -A --sort-by=memory | head -n 20
kubectl top pods -n demo-dev -n demo-prod -n trivy-system -n cert-manager
```

Check Docker Container Resource Usage for Minikube (WSL)
Because your Minikube cluster runs as a Docker container, docker stats shows how much CPU, memory, and PIDs the Minikube container is using against its Docker limit:

```bash
docker stats --no-stream $(minikube status --format='{{.Name}}')

```

## Kubernetes troubleshooting commands

```bash

kubectl get nodes -o wide
kubectl get pods -A -o wide
kubectl get events -A --sort-by=.lastTimestamp

kubectl describe node <node>
kubectl describe pod <pod> -n <namespace>

kubectl logs <pod> -n <namespace> --previous

kubectl top nodes
kubectl top pods -A

kubectl get pvc -A
kubectl get networkpolicy -A

```

### Cluster health
```bash
kubectl get nodes -o wide
kubectl top nodes
```
### Workload health
```bash
kubectl get pods -A -o wide
kubectl get deployments -A
kubectl get events -A --sort-by=.lastTimestamp
```
### Investigate a failing pod
```bash

kubectl describe pod <pod> -n <namespace>
```
### Current and previous container logs
```bash
kubectl logs <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
```

### Resource utilization
```bash
kubectl top pods -A
```
### Networking

```bash
kubectl get svc -A
kubectl get endpointslices -A
kubectl get networkpolicy -A
```

### Storage
```bash
kubectl get pvc -A
kubectl get pv
```

## Flux troubleshooting commands

```bash

flux check
flux get all -A
flux get sources git -A
flux get kustomizations -A
flux get helmreleases -A
flux logs --level=error --all-namespaces

```
