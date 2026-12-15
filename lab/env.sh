export LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="$LAB_DIR/bin:$PATH"
export KUBECONFIG="$LAB_DIR/.local/kubeconfig"
export CHECKPOINT_DISABLE=1
