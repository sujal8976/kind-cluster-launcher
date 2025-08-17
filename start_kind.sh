#!/bin/bash

echo "🚀 KIND Cluster Setup Script"

# Function to check if cluster exists
function cluster_exists() {
  kind get clusters 2>/dev/null | grep -wq "$1"
}

# Prompt for cluster name with existence check
while true; do
  read -p "Enter cluster name [default: kind-cluster]: " CLUSTER_NAME
  CLUSTER_NAME=${CLUSTER_NAME:-kind-cluster}

  if cluster_exists "$CLUSTER_NAME"; then
    echo "⚠️  Cluster '$CLUSTER_NAME' already exists. Please choose a different name."
  else
    break
  fi
done

# Prompt for number of control-plane nodes
read -p "Number of control-plane nodes [default: 1]: " CP_NODES
CP_NODES=${CP_NODES:-1}

# Prompt for number of worker nodes
read -p "Number of worker nodes [default: 2]: " WORKER_NODES
WORKER_NODES=${WORKER_NODES:-2}

# Prompt for ingress (yes/no)
read -p "Expose Ingress ports (80/443) on localhost? [y/N]: " INGRESS
INGRESS=${INGRESS,,}  # lowercase

# Prompt for extra port mapping
read -p "Do you want to expose a custom port? (y/N): " PORT_CHOICE
if [[ "$PORT_CHOICE" == "y" || "$PORT_CHOICE" == "yes" ]]; then
  read -p "Enter host port to expose: " HOST_PORT
  read -p "Enter container port inside cluster: " CONTAINER_PORT
fi

# --- Generate config ---
CONFIG_FILE="kind-config.yaml"

echo "kind: Cluster" > $CONFIG_FILE
echo "apiVersion: kind.x-k8s.io/v1alpha4" >> $CONFIG_FILE
echo "nodes:" >> $CONFIG_FILE

# Add control-plane nodes
for ((i=1; i<=CP_NODES; i++)); do
  echo "  - role: control-plane" >> $CONFIG_FILE
  if [[ $i -eq 1 ]]; then
    echo "    extraPortMappings:" >> $CONFIG_FILE
    if [[ "$INGRESS" == "y" || "$INGRESS" == "yes" ]]; then
      echo "      - containerPort: 80" >> $CONFIG_FILE
      echo "        hostPort: 80" >> $CONFIG_FILE
      echo "        protocol: TCP" >> $CONFIG_FILE
      echo "      - containerPort: 443" >> $CONFIG_FILE
      echo "        hostPort: 443" >> $CONFIG_FILE
      echo "        protocol: TCP" >> $CONFIG_FILE
    fi
    if [[ "$PORT_CHOICE" == "y" || "$PORT_CHOICE" == "yes" ]]; then
      echo "      - containerPort: $CONTAINER_PORT" >> $CONFIG_FILE
      echo "        hostPort: $HOST_PORT" >> $CONFIG_FILE
      echo "        protocol: TCP" >> $CONFIG_FILE
    fi
  fi
done

# Add worker nodes
for ((i=1; i<=WORKER_NODES; i++)); do
  echo "  - role: worker" >> $CONFIG_FILE
done

# --- Create Cluster ---
echo "✅ Generated $CONFIG_FILE"
echo "Creating KIND cluster '$CLUSTER_NAME'..."
kind create cluster --name "$CLUSTER_NAME" --config $CONFIG_FILE

echo -e "\n\n"

# If ingress ports were opened, ask to deploy ingress controller
if [[ "$INGRESS" == "y" ]]; then
  read -p "Do you want to automatically deploy NGINX Ingress Controller? (y/n): " DEPLOY_INGRESS
  if [[ "$DEPLOY_INGRESS" == "y" ]]; then
    echo "Deploying NGINX Ingress Controller..."
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

    echo -e "\n\n"

    echo "Waiting for ingress controller pod to be ready..."
    kubectl wait --namespace ingress-nginx \
      --for=condition=ready pod \
      --selector=app.kubernetes.io/component=controller \
      --timeout=300s

    echo "Ingress controller deployed and ready!"
  fi
fi

echo -e "\n\n"

# Print Cluster Summary
echo "Summary of Cluster:"
kubectl cluster-info --context kind-$CLUSTER_NAME
kubectl get nodes -o wide
