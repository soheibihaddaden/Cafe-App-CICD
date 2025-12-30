pipeline {
  agent any

  environment {
    DOCKERHUB_REPO = "soheibihdd/cafe-app"
    K8S_NAMESPACE  = "cafe"
  }

  stages {
    stage("Checkout") {
      steps { checkout scm }
    }

    stage("Build Docker Image") {
      steps {
        script {
          def sha = sh(script: "git rev-parse --short HEAD", returnStdout: true).trim()
          env.IMAGE = "${DOCKERHUB_REPO}:${sha}"
          dockerImage = docker.build(env.IMAGE)
        }
      }
    }

    stage("Push to Docker Hub") {
      steps {
        script {
          docker.withRegistry("https://index.docker.io/v1/", "dockerhub-creds") {
            dockerImage.push()
          }
        }
      }
    }

    stage("Deploy to Kubernetes (Ansible)") {
      steps {
        withCredentials([file(credentialsId: "kubeconfig-cafe", variable: "KUBECONFIG")]) {
          sh """
            set -e
            ansible-galaxy collection install kubernetes.core --force
            ansible-playbook -i ansible/inventory.ini ansible/deploy.yml \
              --extra-vars "image=${IMAGE} namespace=${K8S_NAMESPACE}"
          """
        }
      }
    }
  }
}
