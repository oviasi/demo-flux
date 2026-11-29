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
