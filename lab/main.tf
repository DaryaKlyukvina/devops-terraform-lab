terraform {
  required_version = ">= 1.5"
}

resource "terraform_data" "cluster" {
  input = filesha256("kind.yaml")
  provisioner "local-exec" {
    command = "bash cluster.sh"
  }
  provisioner "local-exec" {
    when    = destroy
    command = "KUBECONFIG=$PWD/.local/kubeconfig ./bin/kind delete cluster --name darya-lab"
  }
}

resource "terraform_data" "monitoring" {
  triggers_replace = [terraform_data.cluster.id, filesha256("monitoring.yaml"), filesha256("dashboard.json"), filesha256("deploy.sh"), filesha256("exporter.py")]
  provisioner "local-exec" {
    command = "bash deploy.sh"
  }
}
