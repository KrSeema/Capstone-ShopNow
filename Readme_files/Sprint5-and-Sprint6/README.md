[← Back to Main README](../../README.md)

# ShopNow DevOps Capstone Project
## Sprint 5 and Sprint 6 – Monitoring, Testing and Production Readiness

---

## Table of Contents

1. Project Overview
2. Architecture
3. Sprint 5 – Monitoring and Alerting
4. Application Metrics
5. Prometheus Configuration
6. Grafana Dashboards
7. Jenkins Monitoring
8. Alertmanager and Email Notifications
9. LoadBalancer Implementation
10. Sprint 6 – Testing and Documentation
11. Automated Test Cases
12. Jenkins CI/CD Integration
13. Terraform and Ansible Automation
14. Troubleshooting and Resolution
15. Final End-to-End Verification
16. Security Improvements
17. Production Readiness Assessment
18. Cost Optimization
19. Conclusion

---

# 1. Project Overview

ShopNow is a containerized e-commerce application deployed on
Amazon Elastic Kubernetes Service (EKS).

The application consists of:

- React frontend for customers.
- React admin dashboard for order management.
- Node.js and Express backend.
- MongoDB database with persistent storage.

The DevOps implementation integrates:

- Docker
- Amazon Elastic Container Registry (ECR)
- Terraform
- Ansible
- Jenkins
- Amazon EKS
- Kubernetes Horizontal Pod Autoscaler
- Helm
- Prometheus
- Grafana
- Alertmanager

Sprints 1–4 established the infrastructure, containerization,
configuration management and automated CI/CD deployment.

Sprint 5 focuses on monitoring and alerting.

Sprint 6 focuses on automated testing, pipeline integration,
troubleshooting, documentation and production readiness.

---

# 2. Architecture

## 2.1 Infrastructure Details

| Component | Configuration |
|---|---|
| AWS Region | ap-southeast-2 |
| EKS Cluster | seema-shopnow-eks |
| Managed Node Group | seema-shopnow-nodes |
| Worker Instance Type | t3.small |
| Worker Nodes | 2 |
| Jenkins Server | shopnow-jenkins-server |
| Application Namespace | seema-shopnow |
| Monitoring Namespace | monitoring |
| Container Registry | Amazon ECR |
| Infrastructure Provisioning | Terraform |
| Configuration Management | Ansible |
| Monitoring | Prometheus and Grafana |
| Alerting | Alertmanager and Jenkins Email |

## 2.2 Architecture Diagram

```mermaid
flowchart TD
    DEV[Developer] --> GIT[GitHub Repository]
    GIT --> JENKINS[Jenkins CI/CD Pipeline]
    JENKINS --> TEST[Backend Syntax Check]
    TEST --> BUILD[Docker Build]
    BUILD --> ECR[Amazon ECR]
    ECR --> INFRA{Provision Infrastructure?}
    INFRA -->|Yes| TF[Terraform Pipeline]
    TF --> ANSIBLE[Ansible Pipeline]
    ANSIBLE --> DEPLOY[Deploy to Amazon EKS]
    INFRA -->|No| DEPLOY
    DEPLOY --> FRONTEND[Frontend]
    DEPLOY --> ADMIN[Admin Dashboard]
    DEPLOY --> BACKEND[Backend]
    FRONTEND --> BACKEND
    ADMIN --> BACKEND
    BACKEND --> MONGO[MongoDB and EBS Storage]
    DEPLOY --> VALIDATE[Automated Validation]
    VALIDATE --> RESULT[33 Automated Tests]
    BACKEND --> PROM[Prometheus]
    JENKINS --> PROM
    DEPLOY --> PROM
    PROM --> GRAFANA[Grafana]
    PROM --> ALERT[Alertmanager]
    ALERT --> EMAIL[Email Notifications]
    USER[Customer] --> LB[Temporary AWS LoadBalancer]
    LB --> FRONTEND
```

The LoadBalancer was provisioned temporarily for external
application testing and removed afterward to reduce AWS costs.

---

# 3. Sprint 5 – Monitoring and Alerting

## 3.1 Objective

Implement centralized monitoring and alerting for the ShopNow
application, Kubernetes infrastructure and Jenkins CI/CD system.

## 3.2 Tasks

- Install Prometheus and Grafana using Helm.
- Collect Kubernetes infrastructure metrics.
- Instrument the ShopNow backend with Prometheus metrics.
- Configure application monitoring.
- Create Grafana dashboards.
- Monitor Jenkins availability and build-related metrics.
- Configure Alertmanager email notifications.
- Configure Jenkins pipeline failure notifications.
- Validate monitoring and alert delivery.

## 3.3 Monitoring Files

```text
kubernetes/
└── monitoring/
    ├── values.yaml
    ├── application-monitor.yaml
    ├── alert-rules.yaml
    ├── alertmanager-config.yaml
    ├── grafana-dashboard.yaml
    └── jenkins-monitor.yaml
```

## 3.4 Install the Monitoring Stack

The kube-prometheus-stack Helm chart was used to deploy
the monitoring components.

Chart version: `94.5.0`

Create the monitoring namespace:

```bash
kubectl create namespace monitoring \
  --dry-run=client -o yaml | kubectl apply -f -
```

Download the Helm chart using the OCI registry:

```bash
helm pull \
  oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  --version 94.5.0 \
  --destination /tmp
```

Install or upgrade the monitoring stack:

```bash
helm upgrade --install shopnow-monitoring \
  /tmp/kube-prometheus-stack-94.5.0.tgz \
  --namespace monitoring \
  --create-namespace \
  -f kubernetes/monitoring/values.yaml \
  --timeout 5m
```

For an existing installation with previously configured
admission resources, a subsequent upgrade was completed
using `--no-hooks` to avoid additional temporary hook pods
during the worker-node capacity constraint.

Verify the installation:

```bash
helm list -n monitoring

kubectl get pods -n monitoring

kubectl get svc -n monitoring
```

### Screenshot – Monitoring Stack Installation

## 3.5 Monitoring Components

| Component | Purpose |
|---|---|
| Prometheus | Collects and queries metrics |
| Grafana | Visualizes application and infrastructure metrics |
| Alertmanager | Routes and delivers alert notifications |
| Node Exporter | Collects worker-node metrics |
| Kube State Metrics | Collects Kubernetes object metrics |
| Prometheus Operator | Manages monitoring resources |

## 3.6 Resource Optimization

The monitoring stack was configured to operate within the
available capacity of two t3.small worker nodes.

| Setting | Configuration |
|---|---|
| Prometheus Retention | 24 hours |
| Prometheus Retention Size | 500 MB |
| Scrape Interval | 30 seconds |
| Prometheus Memory Request | 256 Mi |
| Prometheus Memory Limit | 512 Mi |
| Grafana Memory Request | 128 Mi |
| Grafana Memory Limit | 512 Mi |
| Monitoring Persistence | Disabled |
| Monitoring Service Type | ClusterIP |

Monitoring persistence was disabled to reduce storage costs.
Consequently, historical monitoring data may be lost when
monitoring pods are recreated.

---

# 4. Application Metrics

## 4.1 Backend Instrumentation

The Node.js backend was instrumented using the `prom-client`
library.

The following application metrics were implemented:

| Metric | Purpose |
|---|---|
| shopnow_http_requests_total | Total HTTP requests |
| shopnow_http_request_duration_seconds | HTTP request duration |
| Default process metrics | CPU, memory and process information |

The HTTP metrics include labels for:

- HTTP method.
- Application route.
- HTTP status code.

Route templates are used to reduce unnecessary metric
cardinality.

The metrics endpoint is:

```text
/metrics
```

## 4.2 Verify Backend Metrics

```bash
kubectl port-forward \
  -n seema-shopnow svc/backend 5000:5000
```

In another terminal:

```bash
curl http://localhost:5000/metrics
```

The endpoint exposes metrics in Prometheus format.

### Screenshot – Backend Metrics Endpoint

---

# 5. Prometheus Configuration

## 5.1 Application ServiceMonitor

The application ServiceMonitor was configured to collect
metrics from the ShopNow backend service.

Configuration file:

```text
kubernetes/monitoring/application-monitor.yaml
```

Apply the configuration:

```bash
kubectl apply \
  -f kubernetes/monitoring/application-monitor.yaml
```

Verify the ServiceMonitor:

```bash
kubectl get servicemonitor -n monitoring
```

## 5.2 Access Prometheus

```bash
kubectl port-forward \
  -n monitoring \
  svc/shopnow-monitoring-kube-pr-prometheus 9090:9090
```

Open:

```text
http://localhost:9090
```

View scrape targets:

```text
http://localhost:9090/targets
```

The ShopNow backend target was successfully verified as UP.

### Screenshot – Prometheus Targets

![Prometheus Targets](../../screenshots/targets.png)

## 5.3 PromQL Queries

Application request rate:

```promql
sum(rate(shopnow_http_requests_total[5m]))
```

HTTP 5xx error rate:

```promql
sum(rate(shopnow_http_requests_total{status_code=~"5.."}[5m]))
```

95th percentile response duration:

```promql
histogram_quantile(
  0.95,
  sum(
    rate(shopnow_http_request_duration_seconds_bucket[5m])
  ) by (le)
)
```

Target availability:

```promql
up
```

Application metrics were successfully collected and queried
during functional verification.

### Screenshot – Prometheus Application Queries

---

# 6. Grafana Dashboards

## 6.1 Access Grafana

```bash
kubectl port-forward \
  -n monitoring \
  svc/shopnow-monitoring-grafana 3000:80
```

Open:

```text
http://localhost:3000
```

![Prometheus Targets](../../screenshots/grafana-1.png)

Grafana uses Prometheus as its data source.

## 6.2 Custom ShopNow Dashboard

Configuration file:

```text
kubernetes/monitoring/grafana-dashboard.yaml
```

Apply the dashboard:

```bash
kubectl apply \
  -f kubernetes/monitoring/grafana-dashboard.yaml
```

The custom dashboard defines the following panels:

| Panel | Purpose |
|---|---|
| HTTP Request Rate | Application traffic |
| HTTP Error Rate | Application errors |
| P95 Response Time | Application latency |
| Backend CPU Usage | CPU utilization |
| Backend Memory Usage | Memory utilization |
| Jenkins Availability | Jenkins health |
| Active Alerts | Current monitoring alerts |
| Backend Availability | Backend scrape availability |
| Jenkins Node Build Count | Node-level build activity |
| Jenkins Queue Size | Pending Jenkins workload |

Live application and infrastructure metrics were
successfully displayed in Grafana.

### Screenshot – ShopNow Grafana Dashboard

![Grafana Dashboard](../../screenshots/grafana-2.png)

---

# 7. Jenkins Monitoring

## 7.1 Jenkins Prometheus Plugin

The Prometheus metrics plugin was installed on Jenkins
to expose Jenkins monitoring metrics.

Metrics endpoint:

```text
/prometheus/
```

The monitoring implementation collects Jenkins availability,
node-level build counts and queue-size metrics.

A dedicated per-pipeline success/failure metric was not
established. Pipeline outcomes are available through
Jenkins build history and email notifications.

## 7.2 Private Network Connectivity

Jenkins and EKS operate in separate VPCs.

VPC peering was configured to allow Prometheus running
inside EKS to access the Jenkins private endpoint.

| Component | Configuration |
|---|---|
| EKS VPC CIDR | 10.0.0.0/16 |
| Jenkins Private Endpoint | 172.31.4.78:8080 |
| Connection | VPC Peering |
| Jenkins Monitoring Protocol | HTTP |
| Authentication | Jenkins API Token |

The implementation includes:

- VPC peering connection.
- EKS route to the Jenkins private IP.
- Return route from the Jenkins VPC.
- Jenkins security group rule allowing monitoring traffic.
- Kubernetes Secret containing Jenkins authentication details.

Credentials are not stored in the Git repository.

### Screenshot – VPC Peering Connection

![VPC Peering](../../screenshots/Sprint5-07-VPC-Peering.png)

## 7.3 Jenkins Scrape Configuration

Configuration file:

```text
kubernetes/monitoring/jenkins-monitor.yaml
```

The ScrapeConfig references a Kubernetes Secret named:

```text
shopnow-jenkins-auth
```

The secret contains the Jenkins username and API token.

Apply the configuration:

```bash
kubectl apply \
  -f kubernetes/monitoring/jenkins-monitor.yaml
```

Verify the resource:

```bash
kubectl get scrapeconfig -n monitoring
```

The Jenkins Prometheus target was successfully verified as UP.

## 7.4 Jenkins Metrics

The following metrics were verified:

```promql
jenkins_node_builds_count
```

```promql
jenkins_queue_size_value
```

These metrics provide visibility into Jenkins build
activity and pending workload.

---

# 8. Alertmanager and Email Notifications

## 8.1 Prometheus Alert Rules

Configuration file:

```text
kubernetes/monitoring/alert-rules.yaml
```

The alert rules cover:

- Backend unavailability.
- High application error rate.
- High worker-node CPU utilization.
- High worker-node memory utilization.
- Kubernetes node not ready.
- Deployment unavailability.
- Jenkins unavailability.

Apply the rules:

```bash
kubectl apply \
  -f kubernetes/monitoring/alert-rules.yaml
```

Verify:

```bash
kubectl get prometheusrule -n monitoring
```

## 8.2 Alertmanager Email Configuration

Alertmanager was configured to send email notifications
using Gmail SMTP.

| Setting | Configuration |
|---|---|
| SMTP Server | smtp.gmail.com |
| SMTP Port | 587 |
| Encryption | STARTTLS |
| Authentication | Gmail App Password |
| Configuration Storage | Kubernetes Secret |

The Alertmanager configuration is stored in the secret:

```text
shopnow-alertmanager-email
```

The repository contains a configuration template without
the actual SMTP credentials.

Verify the Alertmanager resource:

```bash
kubectl get alertmanager -n monitoring
```

## 8.3 Alert Delivery Testing

A temporary Prometheus alert was created using the
expression:

```promql
vector(1)
```

The test alert was configured to fire after 30 seconds.

Validation results:

- Prometheus detected the alert.
- Alertmanager received the firing alert.
- The email notification was successfully delivered.
- The temporary test alert was removed afterward.

An actual deployment-unavailability alert was also
received during deployment troubleshooting.

### Screenshot – Firing Test Alert

![Firing Alert](../../screenshots/email-1.png)

### Screenshot – Alertmanager Email Notification

![Alertmanager Email](../../screenshots/email-2.png)

## 8.4 Jenkins Email Notifications

Jenkins email notifications were configured using Gmail SMTP.

Configuration location:

```text
Manage Jenkins > System > E-mail Notification
```

The Jenkinsfile includes a failure notification in its
post-build configuration.

When a pipeline fails, Jenkins sends an email containing
build-related information.

Both the SMTP test email and an actual pipeline failure
notification were successfully received.

### Screenshot – Jenkins Email Configuration

![Jenkins Email Configuration](../../screenshots/email-2.png)

### Screenshot – Jenkins Pipeline Failure Notification

![Jenkins Failure Email](../../screenshots/email-failure.png)

Sensitive information must be masked in all screenshots.

---

# 9. LoadBalancer Implementation

## 9.1 Objective

Expose the ShopNow frontend temporarily through an AWS
LoadBalancer to validate external application accessibility.

The backend, admin dashboard and MongoDB services remain
internal to the Kubernetes cluster.

## 9.2 Create the LoadBalancer Service

```bash
kubectl expose deployment shopnow-frontend \
  --name=frontend-public \
  --type=LoadBalancer \
  --port=80 \
  --target-port=80 \
  -n seema-shopnow
```

Verify:

```bash
kubectl get svc frontend-public -n seema-shopnow
```

AWS successfully provisioned a Classic Load Balancer
through the Kubernetes AWS service controller.

An ALB-based Ingress implementation was not required
for this temporary external-access demonstration.

### Screenshot – Kubernetes LoadBalancer Service

![Kubernetes LoadBalancer Service](../../screenshots/LoadBalancer-01-Kubernetes-Service.png)

### Screenshot – AWS Classic Load Balancer

![AWS Classic Load Balancer](../../screenshots/LoadBalancer-02-AWS-LoadBalancer.png)

The Kubernetes LoadBalancer service successfully provisioned an internet-facing AWS Classic Load Balancer, providing external access to the ShopNow frontend.

## 9.3 Access the Application

Retrieve the external hostname:

```bash
kubectl get svc frontend-public \
  -n seema-shopnow \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Application URL:

```text
http://<LOADBALANCER-DNS>/seema/
```

Verify HTTP connectivity:

```bash
LB_HOST=$(kubectl get svc frontend-public \
  -n seema-shopnow \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

curl -I "http://${LB_HOST}/seema/"
```

The frontend returned HTTP 200 OK.

The products API was also verified:

```bash
curl "http://${LB_HOST}/seema/api/products"
```

The application returned 12 products after backend
database connectivity was restored.

External browser accessibility and application
functionality were successfully demonstrated.

### Public Application Access Verification

The ShopNow frontend was successfully accessed through the
public AWS Load Balancer DNS endpoint.

The following functionality was verified:

- Successful frontend loading through the public endpoint.
- Product categories, images and prices displayed correctly.
- Products successfully added to the shopping cart.
- Checkout completed successfully.
- Order details persisted in MongoDB.
- Orders accessible through the private admin dashboard.

### Screenshot – ShopNow Public Frontend

![ShopNow Public Frontend](../../screenshots/LoadBalancer-03-ShopNow-Application.png)

### Screenshot – Shopping Cart

![ShopNow Shopping Cart](../../screenshots/frontend_cart.png)

### Screenshot – Successful Checkout

![ShopNow Checkout](../../screenshots/frontend_checkout.png)

The public endpoint was used for functional validation.
The admin dashboard, backend and MongoDB services were
not independently exposed through public Load Balancers.

The Load Balancer DNS hostname is dynamically generated and may change when the service is recreated.

## 9.4 Remove the LoadBalancer

The LoadBalancer was removed after successful testing
to prevent unnecessary AWS charges.

```bash
kubectl delete svc frontend-public -n seema-shopnow
```

Verify that no Classic Load Balancers remain:

```bash
aws elb describe-load-balancers \
  --region ap-southeast-2 \
  --query 'LoadBalancerDescriptions[].LoadBalancerName'
```

Verify that no Application or Network Load Balancers remain:

```bash
aws elbv2 describe-load-balancers \
  --region ap-southeast-2 \
  --query 'LoadBalancers[].LoadBalancerName'
```

Both checks returned empty results during cleanup.

### Screenshot – LoadBalancer Cleanup

![LoadBalancer Cleanup](../../screenshots/LoadBalancer-04-Cleanup.png)

---

# 10. Sprint 6 – Testing and Documentation

## 10.1 Objective

Finalize and validate the ShopNow CI/CD pipeline,
infrastructure, monitoring and application deployment.

## 10.2 Tasks

- Write application functionality test cases.
- Validate Kubernetes deployment success.
- Validate AWS infrastructure integrity.
- Validate monitoring components.
- Integrate automated testing into Jenkins.
- Automate pipeline job triggers.
- Perform final end-to-end testing.
- Document troubleshooting and corrective actions.
- Review production readiness.

## 10.3 Test Directory Structure

```text
tests/
├── test-application.sh
├── test-deployment.sh
├── test-infrastructure.sh
├── test-monitoring.sh
└── run-all-tests.sh
```

The scripts are executed using Bash and terminate with
a failure status when a required validation fails.

---

# 11. Automated Test Cases

## 11.1 Application Tests

Script:

```text
tests/test-application.sh
```

| Test ID | Test Description | Expected Result | Result |
|---|---|---|---|
| APP-01 | Frontend health endpoint | Successful HTTP response | PASS |
| APP-02 | Frontend application page | Application responds | PASS |
| APP-03 | Backend health through frontend proxy | Successful response | PASS |
| APP-04 | Products API | Non-empty products with required fields | PASS |

Execute:

```bash
bash tests/test-application.sh
```

Result: **4/4 tests passed.**

### Screenshot – Application Tests

![Application Tests](../../screenshots/application_test1.png)

## 11.2 Deployment Tests

Script:

```text
tests/test-deployment.sh
```

| Test ID | Test Description | Result |
|---|---|---|
| DEP-01 | Frontend deployment rollout | PASS |
| DEP-02 | Backend deployment rollout | PASS |
| DEP-03 | Admin deployment rollout | PASS |
| DEP-04 | MongoDB StatefulSet rollout | PASS |
| DEP-05 | Frontend service exists | PASS |
| DEP-06 | Backend service exists | PASS |
| DEP-07 | Admin service exists | PASS |
| DEP-08 | MongoDB service exists | PASS |
| DEP-09 | Frontend HPA exists | PASS |
| DEP-10 | Backend HPA exists | PASS |
| DEP-11 | Admin HPA exists | PASS |

Execute:

```bash
bash tests/test-deployment.sh
```

Result: **11/11 tests passed.**

### Screenshot – Deployment Tests

![Deployment Tests](../../screenshots/application_test2.png)

## 11.3 Infrastructure Tests

Script:

```text
tests/test-infrastructure.sh
```

| Test ID | Test Description | Result |
|---|---|---|
| INF-01 | EKS cluster is ACTIVE | PASS |
| INF-02 | EKS managed node group is ACTIVE | PASS |
| INF-03 | Two worker nodes are Ready | PASS |
| INF-04 | Frontend ECR repository exists | PASS |
| INF-05 | Backend ECR repository exists | PASS |
| INF-06 | Admin ECR repository exists | PASS |
| INF-07 | Persistent volume claims are Bound | PASS |
| INF-08 | Terraform configuration validation | PASS |

Execute:

```bash
bash tests/test-infrastructure.sh
```

Result: **8/8 tests passed.**

### Screenshot – Infrastructure Tests

![Infrastructure Tests](../../screenshots/application_test3.png)

## 11.4 Monitoring Tests

Script:

```text
tests/test-monitoring.sh
```

| Test ID | Test Description | Result |
|---|---|---|
| MON-01 | Grafana deployment rollout | PASS |
| MON-02 | Kube State Metrics rollout | PASS |
| MON-03 | Prometheus Operator rollout | PASS |
| MON-04 | Node Exporter DaemonSet rollout | PASS |
| MON-05 | Prometheus resource exists | PASS |
| MON-06 | Alertmanager resource exists | PASS |
| MON-07 | ServiceMonitor resource exists | PASS |
| MON-08 | PrometheusRule resource exists | PASS |
| MON-09 | ScrapeConfig resource exists | PASS |
| MON-10 | Grafana dashboard ConfigMap exists | PASS |

Execute:

```bash
bash tests/test-monitoring.sh
```

Result: **10/10 tests passed.**

### Screenshot – Monitoring Tests

![Monitoring Tests](../../screenshots/application_test4.png)

## 11.5 Complete Automated Test Suite

Execute all test scripts:

```bash
bash tests/run-all-tests.sh
```

### Test Summary

| Test Category | Total | Passed | Failed |
|---|---:|---:|---:|
| Application | 4 | 4 | 0 |
| Deployment | 11 | 11 | 0 |
| Infrastructure | 8 | 8 | 0 |
| Monitoring | 10 | 10 | 0 |
| Total | 33 | 33 | 0 |

**Overall Result: SUCCESS – 33/33 automated checks passed.**

The summary is printed after all four test scripts
complete successfully.

These tests validate functional endpoints, deployment
rollouts, infrastructure status and monitoring resources.
They are not a substitute for comprehensive security,
performance or business-transaction testing.

### Screenshot – Complete End-to-End Test Suite

![End-to-End Tests](../../screenshots/application_test5.png)

## 11.6 Manual Functional Test Cases

Manual application testing was also performed during
the project.

| Test Case | Expected Result | Result |
|---|---|---|
| Open customer frontend | Homepage loads | PASS |
| View products | Product information and images load | PASS |
| Add products to cart | Cart updates correctly | PASS |
| Checkout | Order is processed | PASS |
| Generate invoice | Invoice is generated and saved | PASS |
| View saved invoices | Saved invoice is accessible | PASS |
| Open admin dashboard | Dashboard loads | PASS |
| View order analytics | Order counts and revenue display | PASS |
| Update order status | Updated status is saved | PASS |
| External application access | Frontend accessible through LoadBalancer | PASS |

These results represent manual functional verification
performed during the capstone, not ten additional
automated test cases.

### Admin Dashboard and Order Lifecycle Verification

The ShopNow Admin Dashboard was accessed securely through
Kubernetes port forwarding.

```bash
kubectl port-forward svc/admin 8081:80 -n seema-shopnow
```

Admin dashboard URL:

http://localhost:8081/seema-admin/

The following order management functionality was verified:

| Test Case | Result |
|---|---|
| Public frontend accessibility | Passed |
| Product listing and images | Passed |
| Shopping cart functionality | Passed |
| Checkout and order creation | Passed |
| Order visibility in admin dashboard | Passed |
| Order status: Pending to Ready | Passed |
| Order status: Ready to Collected | Passed |

### Screenshot – Admin Dashboard

![ShopNow Admin Dashboard](../../screenshots/admin_dashboard.png)

### Screenshot – Order Status Update

![ShopNow Order Status](../../screenshots/admin_order_status.png)

The complete order lifecycle was successfully validated:

**Pending → Ready → Collected**

This confirms end-to-end integration between the frontend,
backend API, admin dashboard and MongoDB database.

---

# 12. Jenkins CI/CD Integration

## 12.1 Jenkins Jobs

| Jenkins Job | Purpose |
|---|---|
| shop-now2 | Main application CI/CD pipeline |
| ShopNow-Terraform-Pipeline | Infrastructure provisioning |
| shopnow-ansible | Configuration management |

## 12.2 Main Pipeline Stages

The main Jenkinsfile implements the following workflow:

1. Checkout source code.
2. Prepare Docker image tags.
3. Validate backend syntax.
4. Authenticate with Amazon ECR.
5. Build and push frontend image.
6. Build and push backend image.
7. Build and push admin image.
8. Optionally provision infrastructure.
9. Connect to Amazon EKS.
10. Deploy application manifests.
11. Configure autoscaling.
12. Verify deployment.
13. Execute application smoke tests.
14. Execute post-deployment automated tests.

Docker images are tagged using the Git commit identifier
and the project version tag.

## 12.3 Automatic SCM Trigger

The Jenkins pipeline monitors the GitHub repository using:

```groovy
triggers {
    pollSCM('H/5 * * * *')
}
```

When a source code change is detected, Jenkins
automatically starts the CI/CD pipeline.

The pipeline builds and pushes the Docker images,
deploys the application and performs validation.

## 12.4 Post-Deployment Validation

The following stage was integrated into the main
Jenkinsfile:

```groovy
stage('Post-Deployment Validation') {
    steps {
        sh '''
            bash tests/run-all-tests.sh
        '''
    }
}
```

A failed validation causes the pipeline to fail,
preventing an unsuccessful deployment from being
reported as successful.

---

# 13. Terraform and Ansible Automation

## 13.1 Infrastructure Provisioning Parameter

The main Jenkins pipeline provides a Boolean parameter:

```text
PROVISION_INFRASTRUCTURE
```

| Parameter Value | Behavior |
|---|---|
| false | Build, deploy and validate application |
| true | Build images, provision infrastructure, configure server, deploy and validate |

Infrastructure provisioning is disabled by default
to avoid unnecessary Terraform execution for ordinary
application changes.

## 13.2 Terraform Pipeline

The Terraform pipeline includes:

1. Check environment.
2. Terraform initialization.
3. Terraform format check.
4. Terraform validation.
5. Terraform plan.
6. Manual approval.
7. Terraform apply.
8. Trigger Ansible configuration pipeline.

Terraform commands:

```bash
cd terraform

terraform init

terraform fmt -check

terraform validate

terraform plan -out=jenkins.tfplan

terraform apply jenkins.tfplan
```

The saved plan is applied only after approval.

Terraform state is maintained in an encrypted,
versioned Amazon S3 backend.

## 13.3 Infrastructure Drift Resolution

VPC peering introduced a manually configured route
from the EKS public route table to Jenkins.

Terraform initially detected this route as infrastructure
drift.

The existing route was incorporated into
`terraform/networking.tf`:

```hcl
route {
  cidr_block                = "172.31.4.78/32"
  vpc_peering_connection_id = "pcx-064c00051b4190a34"
}
```

After updating the configuration:

```bash
terraform fmt

terraform validate

terraform plan
```

Terraform reported:

```text
No changes. Your infrastructure matches the configuration.
```

The EKS-side route is now represented in Terraform.
The peering connection and Jenkins-side return route
remain manually managed.

## 13.4 Ansible Automation

The Terraform pipeline triggers the Ansible pipeline
after successful infrastructure provisioning.

```groovy
post {
    success {
        build job: 'shopnow-ansible', wait: true
    }
}
```

The Ansible pipeline performs:

- Dynamic AWS inventory discovery.
- Playbook syntax validation.
- Jenkins EC2 configuration.
- Required package configuration.
- Docker service verification.
- kubectl installation and verification.
- AWS CLI and Git verification.

The Jenkins server configuration and verification
playbooks were executed successfully.

A separate EKS worker configuration playbook exists.
It was not executed because the managed EKS workers
already use the AWS-provided Amazon Linux 2023
environment with containerd.

## 13.5 Unified Pipeline Execution

The main pipeline was executed with:

```text
PROVISION_INFRASTRUCTURE=true
```

### Successful Build Results

| Job | Build Number | Result |
|---|---:|---|
| shop-now2 | 63 | SUCCESS |
| ShopNow-Terraform-Pipeline | 7 | SUCCESS |
| shopnow-ansible | 6 | SUCCESS |

Terraform completed with:

```text
Resources: 0 added, 0 changed, 0 destroyed.
```

The application deployment, smoke tests and all
33 automated validation checks completed successfully.

### Screenshot – Unified Pipeline Success

![Unified Pipeline](../../screenshots/application_test6.png)

### Screenshot – Final Automated Test Summary

![Final Test Summary](../../screenshots/application_test5.png)

### Screenshot – Terraform Apply Success

![Terraform Apply](./Sprint6-11-Terraform-Apply-Success.png)

### Screenshot – Terraform Triggering Ansible

![Terraform Ansible Trigger](./Sprint6-12-Terraform-Ansible-Trigger.png)

---

# 14. Troubleshooting and Resolution

## 14.1 Monitoring Helm Chart Download Failure

Problem:

The Helm chart download from the GitHub release
endpoint experienced connectivity issues.

Resolution:

The chart was downloaded using the OCI registry.

```bash
helm pull \
  oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack \
  --version 94.5.0 \
  --destination /tmp
```

Result: Monitoring chart downloaded successfully.

## 14.2 Grafana OOMKilled

Problem:

Grafana exceeded its configured memory limit.

Resolution:

The Grafana memory limit was increased from
256 Mi to 512 Mi.

The monitoring stack was upgraded using the
updated Helm values.

Result: Grafana became stable and displayed live metrics.

## 14.3 Jenkins Prometheus Target Down

Problem:

Prometheus could not initially access the Jenkins
metrics endpoint.

Resolution:

- Installed the Jenkins Prometheus plugin.
- Configured private VPC peering connectivity.
- Configured the required routes and security group rule.
- Configured Jenkins API token authentication.
- Updated the Jenkins ScrapeConfig.

Result: Jenkins target reported UP.

## 14.4 Kubernetes Pod Capacity Exhaustion

Problem:

Application deployment rollouts failed because
both t3.small nodes had limited pod capacity.

Scheduler message:

```text
Too many pods
```

Each worker node supported a maximum of 11 pods
in the observed cluster configuration.

Resolution:

- Removed unnecessary temporary monitoring hook pods.
- Changed application deployment strategies to Recreate.
- Removed fixed replica counts from HPA-managed deployments.
- Temporarily reduced the EBS CSI controller to one replica.

Example:

```bash
kubectl scale deployment ebs-csi-controller \
  -n kube-system --replicas=1
```

Result: Application deployment rollouts completed.

Trade-off:

The Recreate strategy can cause temporary application
downtime. A single EBS CSI controller also reduces
storage-controller redundancy.

These are budget-constrained capstone adjustments,
not recommended final production settings.

## 14.5 Terraform Provider Initialization Failure

Problem:

Terraform validation failed inside Jenkins because
the required provider was not initialized in the workspace.

Resolution:

Added provider initialization before validation:

```bash
terraform -chdir=terraform init \
  -backend=false \
  -input=false \
  -no-color

terraform -chdir=terraform validate
```

Result: Infrastructure validation passed.

## 14.6 MongoDB Connection Failure After Restart

Problem:

The backend started before MongoDB was available.

The products API returned database buffering errors.

Resolution:

The backend was updated to retry the initial MongoDB
connection every five seconds until successful.

The connection retry behavior was also tested using
isolated Docker containers.

Result:

- Backend connected successfully when MongoDB became available.
- Existing database records were preserved.
- Products API returned 12 products.

## 14.7 MongoDB Persistent Volume Scheduling Issue

Problem:

After restarting the EKS worker nodes, MongoDB
remained Pending.

The compatible Availability Zone had reached its
maximum pod capacity.

Scheduler message:

```text
0/2 nodes are available:
1 Too many pods,
1 node(s) didn't match PersistentVolume's node affinity.
```

Resolution:

The full worker node was temporarily cordoned.

```bash
kubectl cordon \
  ip-10-0-3-61.ap-southeast-2.compute.internal
```

The kube-state-metrics pod was recreated so that
it could schedule on the other worker node.

The full node was then uncordoned:

```bash
kubectl uncordon \
  ip-10-0-3-61.ap-southeast-2.compute.internal
```

MongoDB readiness was verified:

```bash
kubectl wait --for=condition=Ready pod/mongo-0 \
  -n seema-shopnow --timeout=180s
```

Backend connectivity was verified:

```bash
kubectl logs deployment/shopnow-backend \
  -n seema-shopnow --tail=30
```

Result:

```text
MongoDB connected successfully
Database already has 12 products
```

No persistent volume was deleted and no additional
worker node was provisioned.

This was a manual recovery procedure. Node names
change when worker instances are replaced.

## 14.8 Jenkins Agent Label Mismatch

Problem:

The Terraform pipeline requested an agent label
that was not available.

Resolution:

Updated the Terraform pipeline agent configuration:

```groovy
agent {
    label 'shopnow-local-2'
}
```

Result: Terraform pipeline executed successfully.

## 14.9 Jenkins Agent Credential Replacement

The original Jenkins inbound agent credential
required replacement.

A new agent was created with a different node name
while retaining the existing pipeline label.

| Setting | Configuration |
|---|---|
| New Agent Name | shopnow-local-final |
| Pipeline Label | shopnow-local-2 |
| Executors | 1 |
| Connection Method | WebSocket |
| Remote Root | /home/seema/jenkins-agent-final |

The replacement agent was connected successfully
and the old agent was removed.

Existing pipeline label configurations were preserved.

A complete pipeline run on the replacement agent
remains a recommended follow-up verification.

---

# 15. Final End-to-End Verification

## 15.1 Kubernetes Infrastructure

```bash
kubectl get nodes

kubectl get pods -n seema-shopnow

kubectl get pods -n monitoring
```

Final observed application status:

| Application Component | Status |
|---|---|
| Frontend | Running |
| Backend | Running |
| Admin | Running |
| MongoDB | Running |

Both EKS worker nodes were Ready.

## 15.2 Worker Node Configuration

```bash
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,OS:.status.nodeInfo.osImage,RUNTIME:.status.nodeInfo.containerRuntimeVersion,KUBELET:.status.nodeInfo.kubeletVersion'
```

Verified configuration:

| Component | Result |
|---|---|
| Operating System | Amazon Linux 2023 |
| Container Runtime | containerd 2.3.7 |
| Kubelet | v1.36.5 |
| Ready Nodes | 2 |

## 15.3 Final Prometheus Verification

Prometheus scrape targets were verified after
the EKS infrastructure was restarted.

The application, Jenkins and Kubernetes monitoring
targets were reported as UP.

### Screenshot – Final Prometheus Targets

![Final Prometheus Targets](../../screenshots/prometheus.png)

## 15.4 Final Grafana Verification

The ShopNow Grafana dashboard successfully displayed
live monitoring metrics following infrastructure recovery.

### Screenshot – Final Grafana Dashboard

![Final Grafana Dashboard](../../screenshots/grafana-2.png)

## 15.5 Final Validation Summary

| Validation | Result |
|---|---|
| EKS cluster availability | PASS |
| Worker-node readiness | PASS |
| Application deployment | PASS |
| MongoDB connectivity | PASS |
| Persistent data recovery | PASS |
| Application functional testing | PASS |
| LoadBalancer external access | PASS |
| Prometheus monitoring | PASS |
| Grafana visualization | PASS |
| Alertmanager email delivery | PASS |
| Jenkins failure notification | PASS |
| Automated validation | 33/33 PASS |
| Terraform infrastructure validation | PASS |
| Ansible Jenkins configuration | PASS |
| Unified Jenkins pipeline | PASS |
| Replacement Jenkins agent connectivity | PASS |

The unified pipeline and automated tests passed before
the final Jenkins agent replacement.

---

# 16. Security Improvements

The following security measures were implemented:

- IAM roles for AWS infrastructure access.
- Private Kubernetes services for backend and MongoDB.
- Private monitoring connectivity through VPC peering.
- Kubernetes Secrets for monitoring authentication.
- Kubernetes Secret for Alertmanager SMTP credentials.
- Restricted Jenkins security group access.
- Encrypted and versioned Terraform state storage.
- Replacement of the original Jenkins inbound agent.
- Removal of the temporary public LoadBalancer.

Sensitive values such as AWS access keys, Jenkins API
tokens, inbound agent secrets and SMTP passwords
must not be committed to GitHub.

Production security improvements still required:

- HTTPS for Jenkins and public application access.
- Encryption for Jenkins monitoring traffic.
- Least-privilege IAM policies for Terraform automation.
- Kubernetes Secret encryption and external secret management.
- Container image vulnerability scanning.
- Regular credential rotation.

---

# 17. Production Readiness Assessment

## 17.1 Completed Deliverables

| Deliverable | Status |
|---|---|
| Containerized application | Completed |
| Amazon ECR integration | Completed |
| Terraform infrastructure | Completed |
| Ansible Jenkins configuration | Completed |
| Jenkins CI/CD automation | Completed |
| Kubernetes application deployment | Completed |
| Horizontal Pod Autoscaling | Completed |
| Prometheus monitoring | Completed |
| Grafana dashboards | Completed |
| Email alert notifications | Completed |
| External LoadBalancer demonstration | Completed |
| Automated validation | Completed |
| Unified pipeline execution | Completed |
| Infrastructure recovery verification | Completed |

## 17.2 Feedback and Adjustments

Implementation feedback was collected from pipeline
execution results, Kubernetes events, monitoring
alerts and manual application verification.

| Observation | Adjustment |
|---|---|
| Grafana memory exhaustion | Increased memory limit |
| Jenkins metrics unavailable | Configured private connectivity and authentication |
| Deployment rollout failures | Adjusted deployment strategy and replica management |
| Insufficient pod capacity | Reduced temporary and redundant workloads |
| MongoDB startup failure | Implemented database connection retry |
| Terraform infrastructure drift | Added existing EKS-side route to Terraform |
| Missing Terraform provider | Added initialization to infrastructure tests |
| Agent label mismatch | Corrected Terraform agent label |
| Agent credential exposure | Replaced original Jenkins agent |

## 17.3 Known Limitations and Recommendations

| Current Limitation | Recommended Production Improvement |
|---|---|
| Two t3.small worker nodes | Increase node capacity and introduce cluster autoscaling |
| Limited pod scheduling capacity | Maintain sufficient spare capacity for scaling and updates |
| Recreate deployment strategy | Use rolling updates with adequate capacity |
| Single EBS CSI controller replica | Restore controller redundancy |
| Single MongoDB instance | Implement database high availability |
| Database-independent health endpoint | Implement database-aware readiness checks |
| Monitoring storage is temporary | Enable persistent monitoring storage |
| HTTP communication | Implement HTTPS and TLS |
| Manually configured VPC peering | Manage all peering resources through Terraform |
| Hardcoded peering connection identifier | Replace with Terraform resource references or variables |
| Terraform job uses a local repository path | Use a dedicated SCM-managed pipeline workspace |
| Broad Terraform IAM permissions | Implement least-privilege IAM policies |
| Worker Ansible playbook not executed | Align configuration management with managed EKS node requirements |
| Temporary public LoadBalancer | Implement permanent secured ingress when required |
| Limited automated business tests | Add checkout, invoice and order-management integration tests |
| Limited monitoring test coverage | Automate live target and alert delivery validation |
| Replacement agent not used in full pipeline run | Execute a controlled validation build |
| No comprehensive performance testing | Perform load and stress testing |
| No independent stakeholder sign-off | Conduct formal acceptance and production review |

## 17.4 Final Assessment

The ShopNow DevOps capstone successfully demonstrates
an integrated CI/CD, infrastructure automation,
monitoring, alerting and testing workflow.

The application is suitable for a functional
capstone demonstration.

Additional capacity, security, availability and
operational improvements are required before
unrestricted production deployment.

---

# 18. Cost Optimization

The project was implemented with a maximum total
AWS budget target of USD 90.

Cost-saving measures include:

- Using two t3.small EKS worker nodes.
- Stopping the Jenkins EC2 instance when not required.
- Scaling EKS worker nodes to zero during inactivity.
- Removing the temporary AWS LoadBalancer after testing.
- Limiting Prometheus retention.
- Disabling additional monitoring persistent storage.
- Avoiding unnecessary infrastructure provisioning.
- Reusing existing AWS resources.

## 18.1 Scale Down EKS Workers

```bash
aws eks update-nodegroup-config \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --scaling-config minSize=0,maxSize=2,desiredSize=0 \
  --region ap-southeast-2
```

## 18.2 Stop Jenkins EC2

```bash
aws ec2 stop-instances \
  --instance-ids i-0922e19f8e46cdb3e \
  --region ap-southeast-2
```

## 18.3 Restore EKS Workers

```bash
aws eks update-nodegroup-config \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --scaling-config minSize=1,maxSize=2,desiredSize=2 \
  --region ap-southeast-2
```

Wait for the managed node group:

```bash
aws eks wait nodegroup-active \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --region ap-southeast-2
```

## 18.4 Restore Jenkins EC2

```bash
aws ec2 start-instances \
  --instance-ids i-0922e19f8e46cdb3e \
  --region ap-southeast-2
```

Retrieve the current public IP:

```bash
aws ec2 describe-instances \
  --instance-ids i-0922e19f8e46cdb3e \
  --region ap-southeast-2 \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text
```

Update the Jenkins URL and reconnect the local
Jenkins agent when required.

Important:

Scaling workers to zero and stopping Jenkins does not
eliminate all AWS charges. The EKS control plane,
EBS volumes, ECR storage and other retained resources
may continue to incur charges.

The actual total AWS expenditure must be verified
through AWS Billing and Cost Explorer.

---

# 19. Conclusion

The ShopNow DevOps Capstone Project demonstrates
the implementation of an end-to-end DevOps lifecycle
across six sprints.

The completed implementation integrates:

- Application containerization.
- AWS infrastructure provisioning.
- Configuration management.
- Automated CI/CD.
- Kubernetes deployment and autoscaling.
- Centralized monitoring.
- Dashboard visualization.
- Email alert notifications.
- External application accessibility.
- Automated infrastructure and application validation.

The unified Jenkins pipeline successfully executed
Terraform, Ansible, application deployment and
post-deployment validation.

All 33 automated validation checks passed.

Application and monitoring recovery were also
verified following an AWS infrastructure restart.

The project achieves its functional capstone objectives
while documenting the remaining improvements required
for a secure, scalable and highly available
production environment.

---

**Project:** ShopNow DevOps Capstone

**Sprints:** Sprint 5 and Sprint 6

**Author:** Seema Kanwar

**Completion Date:** December 2026

**Project Status:** Functional implementation completed;
production enhancements documented.

EOF
