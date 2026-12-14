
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
    }

    post {
        always {
            sh '''
                docker logout "$ECR_REGISTRY" || true
            '''
        }

        success {
            echo 'Docker image successfully pushed to Amazon ECR!'
        }

        failure {
            echo 'Pipeline failed. Please check the Jenkins console output.'
        }
    }
}
