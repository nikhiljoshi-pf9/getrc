# RC File Generator Script

This script automatically generates an OpenStack RC file for a given namespace by:

* Fetching the `OS_PASSWORD` dynamically from the cluster
* Constructing the `OS_AUTH_URL`
* Constructing the `OS_REGION_NAME`
* Creating a ready-to-use RC file

---

## 🚀 Features

* Eliminates manual portal access
* Dynamically fetches credentials
* Namespace-based RC file generation
* Secure file permissions (`chmod 600`)
* Simple and fast usage

---

## 📋 Prerequisites

Ensure the following are available and configured:

* `kubectl` installed and configured
* Access to the target Kubernetes cluster
* KUBECONFIG of the targeted cluster should be already set. The script does not set KC dynamically.
* Proper permissions to:

  * List pods in the namespace
  * Execute commands inside pods

---

## ⚙️ Usage

```bash
./getrc.sh
```
You will be prompted to enter:

- **Infra Region** (e.g. `abc-xyz`)
- **Workload Region** (e.g. `pqr`)

## Sample Output

```bash
./getrc.sh
Enter Infra Region: disw-qa
Enter Workload Region: pune
Fetching OS_REGION_NAME for namespace: disw-qa-pune ...
Fetching OS_PASSWORD for namespace: disw-qa-pune ...
RC file created: disw-qa-pune.rc
```
