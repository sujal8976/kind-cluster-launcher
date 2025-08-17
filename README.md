# Start Cluster in KIND Script

This repository contains a Bash script (`start_kind.sh`) that helps you quickly set up a [KIND](https://kind.sigs.k8s.io/) (Kubernetes IN Docker) cluster with configurable options such as cluster name, number of control-plane and worker nodes, and optional port mappings for ingress and custom services.  

---

## 📖 Description

The script interactively prompts you for cluster details and generates a `kind-config.yaml` configuration file. It then creates the cluster using `kind create cluster`.  

Features include:

- Customizable **cluster name** (default: `kind-cluster`)  
- Configurable **control-plane nodes** and **worker nodes**  
- Option to expose **Ingress ports (80/443)** to localhost  
- Option to expose **custom host/container ports**  
- Automatic deployment of **NGINX Ingress Controller** (if enabled)  

At the end, the script prints a **cluster summary** showing nodes and cluster info.  

---

## ✅ Prerequisites

Before running this script, you need the following installed:

### **KIND**  
KIND (Kubernetes IN Docker) is a tool for running local Kubernetes clusters using Docker container “nodes.”  
It was primarily designed for **testing Kubernetes itself**, but it is also widely used for **local development** and **CI pipelines** because it’s lightweight and easy to set up.  

- **Official Page**: [https://kind.sigs.k8s.io/](https://kind.sigs.k8s.io/)  
- **Install Guide**: [https://kind.sigs.k8s.io/docs/user/quick-start/#installation](https://kind.sigs.k8s.io/docs/user/quick-start/#installation)  

---

### **kubectl**  
kubectl is the official **Kubernetes command-line tool**. It enables communication with the Kubernetes API and the cluster’s control plane.  
With kubectl, you can:  
1. Deploy applications  
2. Inspect and manage cluster resources  
3. Monitor workloads and nodes  

- **Official Page**: [https://kubernetes.io/docs/reference/kubectl/](https://kubernetes.io/docs/reference/kubectl/)  
- **Install Guide**: [https://kubernetes.io/docs/tasks/tools/](https://kubernetes.io/docs/tasks/tools/)  

---

### **cloud-provider-kind** (Optional, required for ingress or LoadBalancer support)  
While KIND is a very versatile, efficient, and cost-effective tool for Kubernetes testing, it does not natively support all **cloud-provider-dependent features** — particularly **LoadBalancers**.  
This limitation can create a gap in testing and complicate exposing applications running inside the cluster.  

**cloud-provider-kind** addresses this limitation by providing an **agnostic and lightweight cloud-provider implementation** for KIND. It enables features like **LoadBalancer services** in local clusters, making KIND much closer to real cloud-based Kubernetes environments.  

- **GitHub Page**: [https://github.com/kubernetes-sigs/cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind)  

---

## 🚀 Usage

1. Clone this repository or copy the script.  
2. Make the script executable:  
   ```bash
   chmod +x start_kind.sh
   ```
3. Run the script:
    ```bash
    ./start_kind.sh
    ```
4. Follow the prompts to configure your cluster.
---

## 📸 Screenshots

Here’s how the script looks in action:

<p align="center">
  <img src="screenshots/ss_1.png" alt="Prompting for cluster details" width="400" height="450"/>
  <img src="screenshots/ss_2.png" alt="Generated kind-config.yaml" width="500" height="450"/>
</p>

**NOTE:** If you want Ingress or LoadBalancer support, Make sure to run **cloud-provider-kind** in background.

<p align="center">
  <img src="screenshots/ss_3.png" alt="Cluster creation in progress" width="600"/>
  <img src="screenshots/ss_4.png" alt="Cluster summary after creation" width="600"/>
</p>

---

## 📂 Generated Files
`kind-config.yaml`: Auto-generated KIND cluster configuration. 
