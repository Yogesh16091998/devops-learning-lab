
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '372014757799'
        ECR_REPOSITORY = 'aws-devops-cicd'

        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        DOCKER_IMAGE = "${ECR_REGISTRY}/${ECR_REPOSITORY}"

        DOCKERFILE_DIR = 'AWS/Project-02-CICD-Jenkins-Docker'

        EC2_HOST = '54.92.233.50'
        EC2_USER = 'ec2-user'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                sh 'git rev-parse --short HEAD'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    set -eu

                    docker build \
                      -t "${DOCKER_IMAGE}:${BUILD_NUMBER}" \
                      -f "${DOCKERFILE_DIR}/Dockerfile" \
                      "${DOCKERFILE_DIR}"

                    docker tag \
                      "${DOCKER_IMAGE}:${BUILD_NUMBER}" \
                      "${DOCKER_IMAGE}:latest"
                '''
            }
        }

        stage('Login to Amazon ECR') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {
                    sh '''
                        set +x

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        aws ecr get-login-password \
                          --region "$AWS_REGION" | \
                        docker login \
                          --username AWS \
                          --password-stdin "$ECR_REGISTRY"
                    '''
                }
            }
        }

        stage('Push Image to ECR') {
            steps {
                sh '''
                    set -eu

                    docker push "${DOCKER_IMAGE}:${BUILD_NUMBER}"
                    docker push "${DOCKER_IMAGE}:latest"
                '''
            }
        }

        stage('Deploy to EC2') {
            steps {
                sshagent(credentials: ['ec2-ssh-credentials']) {
                    sh '''
                        set -eu

                        REMOTE_IMAGE="${DOCKER_IMAGE}:${BUILD_NUMBER}"

                        ssh \
                          -o StrictHostKeyChecking=accept-new \
                          -o ConnectTimeout=10 \
                          "${EC2_USER}@${EC2_HOST}" \
                          "bash -s" <<EOF

set -euo pipefail

echo "Logging in to Amazon ECR..."

aws ecr get-login-password \
  --region ${AWS_REGION} | \
docker login \
  --username AWS \
  --password-stdin ${ECR_REGISTRY}

echo "Pulling Docker image: ${REMOTE_IMAGE}"

docker pull ${REMOTE_IMAGE}

echo "Stopping old container..."

docker stop aws-devops-website || true
docker rm aws-devops-website || true

echo "Starting new container..."

docker run -d \
  --name aws-devops-website \
  --restart unless-stopped \
  -p 80:80 \
  ${REMOTE_IMAGE}

echo "Verifying deployment..."

sleep 3

docker ps --filter name=aws-devops-website

curl -fsS http://localhost/ > /dev/null

echo "Deployment successful!"

EOF
                    '''
                }
            }
        }
    }

    post {
        always {
            sh '''
                docker logout "$ECR_REGISTRY" || true
            '''
        }

        success {
            echo 'CI/CD Pipeline completed successfully!'
            echo 'Docker image built, pushed to ECR and deployed to EC2.'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins Console Output.'
        }
    }
}
