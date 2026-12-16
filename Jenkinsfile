pipeline {
  agent { label 'docker-maven-trivy' }
  options {
        buildDiscarder(logRotator(
            numToKeepStr: '1',
            daysToKeepStr: '7',
            artifactNumToKeepStr: '1',
            artifactDaysToKeepStr: '1'
        ))}
  tools {
    maven 'maven3'
  }
  environment {
    SONAR_IP = '3.110.209.174'
    ECR_REGISTRY = '642433525364.dkr.ecr.ap-south-1.amazonaws.com'
    IMAGE_REPO = "${ECR_REGISTRY}/uma-devsecops-demo"
    TMPDIR = '/var/tmp'
    TRIVY_CACHE_DIR = '/home/jenkins/.cache/trivy'
  }

  stages {
    stage('Trivy FS Scan') {
      steps {
        sh 'trivy fs --exit-code 1 --severity HIGH,CRITICAL .'
      }
    }

    stage('Build & Sonar') {
      steps {
        withCredentials([string(credentialsId: 'sonarqube-token', variable: 'SONAR_TOKEN')]) {
          sh 'mvn clean verify sonar:sonar \
  -Dsonar.projectKey=uma-devsecops-demo \
  -Dsonar.host.url="http://${SONAR_IP}:9000" \
  -Dsonar.token="${SONAR_TOKEN}" \
  -Dsonar.qualitygate.wait=true'
        }
      }
    }

    stage('ECR Login') {
      steps {
        sh 'aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin $ECR_REGISTRY'
      }
    }

    stage('Build Image') {
      steps {
        sh 'export DOCKER_BUILDKIT=1 && docker build --platform linux/amd64 -t "$IMAGE_REPO:$BUILD_NUMBER" -t "$IMAGE_REPO:latest" .'
      }
    }

    stage('Trivy Image Scan') {
      steps {
        sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL "$IMAGE_REPO:$BUILD_NUMBER"'
       }
     }

     stage('Push to ECR') {
       steps {
        sh 'docker push "$IMAGE_REPO:$BUILD_NUMBER"'
        sh 'docker push "$IMAGE_REPO:latest"'
        }

    } 

    stage('Update Deployment') {
      steps {
        sh 'sed -i "s|image:.*|image: $IMAGE_REPO:$BUILD_NUMBER|g" deploy-svc.yaml'
      }
    }

    stage('Deploy to Kubernetes') {
        steps {
            sh '''#!/bin/bash -l
        export KUBECONFIG=/home/jenkins/.kube/config

        aws eks update-kubeconfig \
        --region ap-south-1 \
        --name Uma-devsecops-eks \
        --kubeconfig /home/jenkins/.kube/config

        kubectl create ns uma-devsecops --dry-run=client -o yaml | kubectl apply -f -
        kubectl apply -n uma-devsecops -f deploy-svc.yaml

        kubectl rollout status -n uma-devsecops deployment/uma-devsecops-demo --timeout=60s || {
        kubectl rollout undo -n uma-devsecops deployment/uma-devsecops-demo || true
        exit 1
        }
        '''
       }
    }
  }
  post {
  success { echo "Build ${env.BUILD_NUMBER} succeeded" }
  failure { echo "Build ${env.BUILD_NUMBER} failed" }
  always  { echo "Build ${env.BUILD_NUMBER} finished" }
}
}


    