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

# Vulnerability
 


 
``` bash 
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ kubectl get vulnerabilityreports -A
NAMESPACE   NAME                                          REPOSITORY      TAG           SCANNER   AGE
demo-dev    replicaset-demo-nginx-dev-85f947fd97-nginx    library/nginx   1.25-alpine   Trivy     44h
demo-dev    replicaset-dev-web-app-6f6696cbcc-nginx       library/nginx   1.25-alpine   Trivy     44h
demo-prod   replicaset-demo-nginx-prod-85f947fd97-nginx   library/nginx   1.25-alpine   Trivy     44h
demo-prod   replicaset-prod-web-app-58c5f9f57c-nginx      library/nginx   1.25-alpine   Trivy     44h

```

```bash
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ kubectl get vulnerabilityreport replicaset-prod-web-app-58c5f9f57c-nginx -n demo-prod -o yaml | grep -A 8 "vulnerabilityID:"
    vulnerabilityID: CVE-2023-42363
  - fixedVersion: 1.36.1-r19
    installedVersion: 1.36.1-r15
    lastModifiedDate: "2026-06-17T06:23:46Z"
    links: []
    packagePURL: pkg:apk/alpine/busybox@1.36.1-r15?arch=x86_64&distro=3.19.1
    primaryLink: https://avd.aquasec.com/nvd/cve-2023-42364
    publishedDate: "2023-11-27T23:15:07Z"
    resource: busybox
--
    vulnerabilityID: CVE-2023-42364
  - fixedVersion: 1.36.1-r19
    installedVersion: 1.36.1-r15
    lastModifiedDate: "2026-06-17T06:23:46Z"
    links: []
    packagePURL: pkg:apk/alpine/busybox@1.36.1-r15?arch=x86_64&distro=3.19.1
    primaryLink: https://avd.aquasec.com/nvd/cve-2023-42365
    publishedDate: "2023-11-27T23:15:07Z"
    resource: busybox
--
......

```

``` bash
kyverno

kubectl get clusterpolicyreport

ovidiu@LAPTOP-E76C1RER:~/demo-flux$ kubectl get policyreport -n demo-prod -o yaml | grep -E "result:|message:|name:" -B 1 -A 2
      app.kubernetes.io/managed-by: kyverno
    name: 00723660-2c5a-42b7-9a6f-1d70e397d048
    namespace: demo-prod
    ownerReferences:
--
      kind: Pod
      name: demo-nginx-prod-85f947fd97-gdvwr
      uid: 00723660-2c5a-42b7-9a6f-1d70e397d048
    resourceVersion: "319350"
--
  results:
  - message: 'validation error: Privileged containers are not allowed. rule disallow-privileged
      failed at path /spec/containers/0/securityContext/'
    policy: baseline-pod-security
    result: fail
    rule: disallow-privileged
    scored: true
--
      seconds: 1796162620
  - message: 'validation error: CPU and memory limits are required on all containers.
      rule require-resource-limits failed at path /spec/containers/0/resources/limits/'
    policy: baseline-pod-security
    result: fail
    rule: require-resource-limits
    scored: true
--
```

Trivy finds problems (vulnerabilities, misconfigs, secrets), and Kyverno decides what is allowed into the cluster. You connect them at three points.

``` bash
Build/CI ──► Trivy scan (gate) ──► push to ACR ──► cosign sign/attest
                                                        │
Cluster:  Kyverno admission ──► verify signature/attestation, enforce policies
          Trivy Operator   ──► continuous in-cluster scanning (reports)

```

Recommended implementation roadmap
Application access POC
0/10
```bash
[ ] Enable and validate Ingress controller
[ ] Create Podinfo DEV Ingress
[ ] Create Podinfo PROD Ingress
[ ] Deploy Ingress resources through Flux
[ ] Configure Windows hosts file
[ ] Access Podinfo from Windows browser
[ ] Configure Nginx Ingress
[ ] Integrate cert-manager for HTTPS
[ ] Install Prometheus and Grafana
[ ] Configure KEDA autoscaling demonstration

```

``` bash

Enterprise security best practices

Requirement	                Recommended implementation
Git repository security	        Private repositories
Production approvals	        Protected branches and CODEOWNERS
Flux authentication	        Separate read-only deploy keys
Secrets management	        SOPS or External Secrets Operator
Cluster access	                RBAC and workload identity
Admission control	        Kyverno
Vulnerability scanning	        Trivy
Credential scanning	        Gitleaks
Certificate management	        cert-manager
Monitoring	                Prometheus and Grafana
Disaster recovery	        Velero and GitOps
Infrastructure provisioning	Terraform

```

``` bash 

Platform implementation roadmap

### Phase 1 — Observability
[ ] Prometheus
[ ] Grafana
[ ] Alertmanager
[ ] Flux metrics
[ ] Podinfo ServiceMonitor

### Phase 2 — Security and governance
[ ] Gitleaks
[ ] SOPS + Age
[ ] ResourceQuota / LimitRange
[ ] NetworkPolicies

### Phase 3 — Platform reliability
[ ] Velero
[ ] External MinIO
[ ] Backup and restore testing
[ ] Traefik through Flux

### Phase 4 — Advanced operations
[ ] Loki + Alloy
[ ] Flagger canary deployments
[ ] OpenTelemetry
[ ] Multi-cluster Flux

```

### gitleaks

Gitleaks is an open-source secret-scanning tool that detects sensitive information in source code, configuration files and Git history, including:
```bash
- AWS and Azure credentials.
- GitHub personal access tokens.
- API keys and passwords.
- TLS private keys.
- Database connection credentials.
- Kubernetes Secrets containing recognizable credentials.
```
Unlike .gitignore, which excludes specified files from Git tracking, Gitleaks examines file contents for potential secrets.


``` bash

ovidiu@LAPTOP-E76C1RER:~/demo-flux$ docker pull ghcr.io/gitleaks/gitleaks:latest
latest: Pulling from gitleaks/gitleaks
d49a2dee86fb: Pull complete
d92b655ae8e2: Pull complete
61fdfd7c0175: Pull complete
a43ab0c74cc4: Pull complete
Digest: sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f
Status: Downloaded newer image for ghcr.io/gitleaks/gitleaks:latest
ghcr.io/gitleaks/gitleaks:latest

ovidiu@LAPTOP-E76C1RER:~/demo-flux$ docker run --rm ghcr.io/gitleaks/gitleaks:latest version
v8.30.1
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ cd ~/demo-flux
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ docker run --rm \
>   --network none \
>   -v "$PWD:/repo:ro" \
>   ghcr.io/gitleaks/gitleaks:latest \
>   git /repo \
>   --log-opts="--all" \
>   --redact \
>   --verbose

    ○
    │╲
    │ ○
    ○ ░
    ░    gitleaks

1:59AM INF 39 commits scanned.
1:59AM INF scanned ~338004 bytes (338 KB) in 3.42s
1:59AM INF no leaks found
ovidiu@LAPTOP-E76C1RER:~/demo-flux$

```
``` bash
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ openssl genpkey -algorithm RSA \
>   -pkeyopt rsa_keygen_bits:2048 \
>   -out gitleaks-test.txt
.............+++++
.....................................................................................................................................................................+++++
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ git add gitleaks-test.txt
ovidiu@LAPTOP-E76C1RER:~/demo-flux$
ovidiu@LAPTOP-E76C1RER:~/demo-flux$
ovidiu@LAPTOP-E76C1RER:~/demo-flux$
ovidiu@LAPTOP-E76C1RER:~/demo-flux$
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ docker run --rm \
ne \
  -v "$PWD:/repo:ro" \
  -w>   --network none \
>   -v "$PWD:/repo:ro" \
io/gitleaks/gitl>   -w /repo \
>   ghcr.io/gitleaks/gitleaks:latest \
git --staged --r>   git --staged --redact --verbose

    ○
    │╲
    │ ○
    ○ ░
    ░    gitleaks

Finding:     REDACTED
Secret:      REDACTED
RuleID:      private-key
Entropy:     6.008715
File:        gitleaks-test.txt
Line:        1
Fingerprint: gitleaks-test.txt:private-key:1

2:59AM INF 0 commits scanned.
2:59AM INF scanned ~1708 bytes (1.71 KB) in 109ms
2:59AM WRN leaks found: 1

```

```bash 

### Gitleaks runs on my laptop and in GitHub Actions. I do not need to install Gitleaks inside Minikube.

### My Kubernetes security layers

Technology	Responsibility	                  Status
.gitignore	Exclude sensitive files	          Existing
Gitleaks	Detect exposed secrets	          To implement
SOPS + Age	Encrypt Kubernetes Secrets	  Future
GitHub Actions	Automated security validation	  To implement
Flux CD	        GitOps reconciliation	          Existing
Kyverno	        Kubernetes admission policies	  Existing
Trivy Operator	Vulnerability scanning	          Existing
cert-manager	Certificate lifecycle	          Existing

## ingress

``` bash 
ovidiu@LAPTOP-E76C1RER:~/demo-flux$ kubectl get ing -A
NAMESPACE   NAME           CLASS   HOSTS                    ADDRESS        PORTS     AGE
demo-dev    echo-node      nginx   echo-dev.demo.test       192.168.49.2   80, 443   18h
demo-dev    php-app        nginx   php-dev.demo.test        192.168.49.2   80, 443   4h12m
demo-dev    podinfo-dev    nginx   podinfo-dev.demo.test    192.168.49.2   80, 443   16d
demo-prod   podinfo-prod   nginx   podinfo-prod.demo.test   192.168.49.2   80, 443   16d
```


```
## cert-manager

Work down the chain: controller → issuer → Certificate → CertificateRequest → Secret.
```
# 1. Installed and running?
flux get helmreleases -A
kubectl -n cert-manager get pods

# 2. Are issuers and certificates Ready?
kubectl get clusterissuer
kubectl get certificate,certificaterequest -A

# 3. Why not? Read Status and Events
kubectl describe clusterissuer <name>
kubectl -n demo-dev describe certificate podinfo-dev-tls
kubectl -n demo-dev describe certificaterequest <name>

# 4. Controller logs
kubectl -n cert-manager logs deploy/cert-manager --tail=50

openssl s_client -connect 127.0.0.1:9443 -servername podinfo-dev.demo.test </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName

```
