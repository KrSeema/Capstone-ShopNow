pipeline {
    agent none
    environment {
        AWS_REGION = 'ap-southeast-2'
        AWS_ACCOUNT_ID = '495504746163'
        ECR_REGISTRY = '495504746163.dkr.ecr.ap-southeast-2.amazonaws.com'
        USER_NAME = 'seema'
    }

    parameters {
        booleanParam(
            name: 'PROVISION_INFRASTRUCTURE',
            defaultValue: false,
            description: 'Run Terraform provisioning and downstream Ansible configuration'
        )
    }

    
    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {
        stage('Build and Publish Images') {
            agent {
                label 'shopnow-local-2'
            }
            stages {
                stage('Checkout') {
                    steps {
                        checkout scm
                    }
                }

                stage('Prepare Image Tags') {
                    steps {
                        script {
                            env.IMAGE_TAG = sh(
                                script: 'git rev-parse --short HEAD',
                                returnStdout: true
                            ).trim()
                        }
                        echo "Building images with tag: ${IMAGE_TAG}"
                    }
                }
                stage('Test - Backend Syntax') {
                    steps {
                        sh '''
                            docker run --rm \
                                -v "$WORKSPACE/backend:/app:ro" \
                                -w /app \
                                node:22-alpine \
                                node --check server.js

                            echo "Backend syntax check passed"
                        '''
                    }
                }
                stage('ECR Login') {
                    steps {
                        sh '''
                            aws ecr get-login-password --region $AWS_REGION |
                            docker login --username AWS --password-stdin $ECR_REGISTRY
                        '''
                    }
                }

                stage('Build and Push Frontend') {
                    steps {
                        sh '''
                            docker build \
                              --build-arg USER_NAME=$USER_NAME \
                              -t $ECR_REGISTRY/seema-shopnow/frontend:v1 \
                              -t $ECR_REGISTRY/seema-shopnow/frontend:$IMAGE_TAG \
                              ./frontend

                            docker push $ECR_REGISTRY/seema-shopnow/frontend:v1
                            docker push $ECR_REGISTRY/seema-shopnow/frontend:$IMAGE_TAG
                        '''
                    }
                }

                stage('Build and Push Backend') {
                    steps {
                        sh '''
                            docker build \
                              -t $ECR_REGISTRY/seema-shopnow/backend:v1 \
                              -t $ECR_REGISTRY/seema-shopnow/backend:$IMAGE_TAG \
                              ./backend

                            docker push $ECR_REGISTRY/seema-shopnow/backend:v1
                            docker push $ECR_REGISTRY/seema-shopnow/backend:$IMAGE_TAG
                        '''
                    }
                }

                stage('Build and Push Admin') {
                    steps {
                        sh '''
                            docker build \
                              --build-arg USER_NAME=$USER_NAME \
                              -t $ECR_REGISTRY/seema-shopnow/admin:v1 \
                              -t $ECR_REGISTRY/seema-shopnow/admin:$IMAGE_TAG \
                              ./admin

                            docker push $ECR_REGISTRY/seema-shopnow/admin:v1
                            docker push $ECR_REGISTRY/seema-shopnow/admin:$IMAGE_TAG
                        '''
                    }
                }
            }
            post {
                always {
                    sh 'docker logout $ECR_REGISTRY || true'
                }
            }
        }

        stage('Infrastructure and Configuration Management') {
            when {
                expression { params.PROVISION_INFRASTRUCTURE }
            }
            steps {
                build job: 'ShopNow-Terraform-Pipeline',
                      wait: true,
                      propagate: true
            }
        }

        stage('Deploy and Validate Application') {
            agent {
                label 'shopnow-local-2'
            }
            stages {
                stage('Connect to EKS') {
                    steps {
                        sh '''
                            aws eks update-kubeconfig \
                                --region "$AWS_REGION" \
                                --name seema-shopnow-eks

                            kubectl get nodes
                        '''
                    }
                }
                stage('Deploy Application to EKS') {
                    steps {
                        sh '''
                            set -e

                            MANIFESTS=kubernetes/k8s-manifests

                            kubectl apply -f "$MANIFESTS/namespace/"
                            kubectl apply -f "$MANIFESTS/mongo/"

                            kubectl rollout status statefulset/mongo \
                                -n seema-shopnow --timeout=300s

                            for APP in backend frontend admin; do
                                kubectl apply -f "$MANIFESTS/$APP/service.yaml"

                                kubectl set image \
                                    -f "$MANIFESTS/$APP/deployment.yaml" \
                                    "$APP=$ECR_REGISTRY/seema-shopnow/$APP:$IMAGE_TAG" \
                                    --local -o yaml | kubectl apply -f -
                            done
                        '''
                    }
                }
                stage('Configure Auto Scaling') {
                    steps {
                        sh '''
                            kubectl apply -f kubernetes/k8s-manifests/hpa/hpa.yaml

                            kubectl get hpa -n seema-shopnow
                        '''
                    }
                }
                stage('Verify Deployment') {
                    steps {
                        sh '''
                            set -e

                            for APP in backend frontend admin; do
                                kubectl rollout status deployment/shopnow-$APP \
                                    -n seema-shopnow --timeout=300s
                            done

                            kubectl get pods,svc,hpa -n seema-shopnow
                        '''
                    }
                }
                stage('Application Smoke Tests') {
                    steps {
                        sh '''
                            set -e

                            kubectl port-forward svc/backend 18080:5000 \
                                -n seema-shopnow > /tmp/shopnow-portforward.log 2>&1 &

                            PF_PID=$!
                            trap 'kill "$PF_PID" 2>/dev/null || true' EXIT

                            curl --fail --silent --show-error \
                                --retry 10 --retry-connrefused --retry-delay 2 \
                                http://127.0.0.1:18080/api/health

                            curl --fail --silent --show-error \
                                http://127.0.0.1:18080/api/products \
                                -o /dev/null

                            echo "Application smoke tests passed"
                        '''
                    }
                }

                stage('Post-Deployment Validation') {
                    steps {
                        sh '''
                            bash tests/run-all-tests.sh
                        '''
                    }
                }
            }
        }

    }

    post {
        failure {
            mail to: 'seemakr1122@gmail.com',
                 subject: "ShopNow Pipeline FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "ShopNow pipeline failed.\nCheck console output: ${env.BUILD_URL}console"
        }

        always {
            echo "ShopNow pipeline execution completed"
        }
    }
}
