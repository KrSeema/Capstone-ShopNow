# ShopNow – DevOps Capstone Project

## Project Overview

ShopNow is a cloud-based e-commerce application implementing
an end-to-end DevOps lifecycle using AWS, Docker, Terraform,
Ansible, Jenkins, Kubernetes, Prometheus and Grafana.

The project demonstrates infrastructure automation,
continuous integration, continuous deployment, container
orchestration, monitoring, alerting and automated testing.

The implementation is divided into six sprints, covering
the complete DevOps lifecycle from application
containerization to production-readiness assessment.

---

## Project Objectives

- Containerize the ShopNow application using Docker.
- Store and manage container images using Amazon ECR.
- Provision AWS infrastructure using Terraform.
- Automate server configuration using Ansible.
- Implement continuous integration and deployment using Jenkins.
- Deploy and manage applications on Amazon EKS.
- Configure Kubernetes horizontal pod autoscaling.
- Implement centralized monitoring and alerting.
- Validate external application access using AWS LoadBalancer.
- Automate application, deployment and infrastructure testing.
- Evaluate production readiness and optimize AWS costs.

---

## Application Components

| Component | Technology | Purpose |
|---|---|---|
| Frontend | React.js and Nginx | Customer shopping interface |
| Backend | Node.js and Express.js | Application APIs and business logic |
| Admin | React.js and Nginx | Order and administration dashboard |
| Database | MongoDB | Persistent application data |

---

## Technology Stack

| Category | Technology |
|---|---|
| Cloud Provider | Amazon Web Services |
| Source Control | Git and GitHub |
| Containerization | Docker |
| Container Registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| CI/CD | Jenkins |
| Container Orchestration | Amazon EKS and Kubernetes |
| Package Management | Helm |
| Autoscaling | Kubernetes HPA |
| Persistent Storage | Amazon EBS |
| Load Balancing | AWS LoadBalancer |
| Monitoring | Prometheus |
| Visualization | Grafana |
| Alerting | Alertmanager and Jenkins Email |
| Automated Testing | Bash, curl and kubectl |

---

## DevOps Architecture

```mermaid
flowchart TD
    DEV[Developer] --> GIT[GitHub]
    GIT --> JENKINS[Jenkins CI/CD]
    JENKINS --> TEST[Backend Syntax Validation]
    TEST --> DOCKER[Docker Build]
    DOCKER --> ECR[Amazon ECR]
    ECR --> CHECK{Provision Infrastructure?}
    CHECK -->|Yes| TF[Terraform]
    TF --> ANSIBLE[Ansible]
    ANSIBLE --> EKS[Amazon EKS]
    CHECK -->|No| EKS
    EKS --> FRONTEND[Frontend]
    EKS --> ADMIN[Admin Dashboard]
    EKS --> BACKEND[Backend]
    FRONTEND --> BACKEND
    ADMIN --> BACKEND
    BACKEND --> MONGO[MongoDB]
    MONGO --> EBS[Amazon EBS]
    EKS --> HPA[Horizontal Pod Autoscaler]
    EKS --> VALIDATION[Automated Validation]
    VALIDATION --> RESULTS[33 Automated Tests]
    BACKEND --> PROM[Prometheus]
    EKS --> PROM
    JENKINS --> PROM
    PROM --> GRAFANA[Grafana]
    PROM --> ALERT[Alertmanager]
    ALERT --> EMAIL[Email Notifications]
    USER[Customer] --> LB[Temporary AWS LoadBalancer]
    LB --> FRONTEND
```

The LoadBalancer was provisioned temporarily for external
application validation and removed after successful testing.

---

## Sprint Implementation Summary

### Sprint 1 – Dockerization and Amazon ECR

- Created Docker images for frontend, backend and admin.
- Configured Amazon ECR repositories.
- Implemented Jenkins continuous integration.
- Automated Docker image builds and pushes to ECR.

**Status: Completed**

### Sprint 2 – Terraform and Amazon EKS

- Provisioned AWS networking infrastructure.
- Created VPC, subnets, route tables and IAM roles.
- Provisioned Amazon EKS and managed worker nodes.
- Configured encrypted remote Terraform state storage.
- Deployed ShopNow application components on Kubernetes.
- Configured MongoDB persistent storage.

**Status: Completed**

### Sprint 3 – Ansible Configuration Management

- Created Ansible playbooks for server configuration.
- Configured dynamic AWS inventory.
- Automated Jenkins server configuration and verification.
- Integrated Ansible with the Terraform pipeline.
- Validated Docker, kubectl, AWS CLI and Git.

**Status: Jenkins server configuration completed**

The separate worker configuration playbook was not executed.
EKS-managed workers use the AWS-provided containerd runtime.

### Sprint 4 – Jenkins CI/CD and Kubernetes Deployment

- Implemented multi-stage Jenkins CI/CD pipeline.
- Automated Docker image builds and ECR pushes.
- Automated application deployment to Amazon EKS.
- Configured readiness and liveness probes.
- Installed Kubernetes Metrics Server.
- Configured Horizontal Pod Autoscalers.
- Verified automatic scale-up and scale-down.
- Validated application functionality.

**Status: Completed**

### Sprint 5 – Monitoring and Alerting

- Installed Prometheus and Grafana using Helm.
- Instrumented the backend with application metrics.
- Created custom Grafana dashboards.
- Configured Jenkins monitoring through VPC peering.
- Configured Prometheus alert rules.
- Configured Alertmanager email notifications.
- Verified Jenkins pipeline failure notifications.
- Demonstrated external application access using AWS LoadBalancer.

**Status: Completed**

### Sprint 6 – Testing and Production Readiness

- Created automated application test cases.
- Implemented deployment validation.
- Implemented infrastructure integrity checks.
- Implemented monitoring validation.
- Integrated automated testing into Jenkins.
- Unified Terraform, Ansible and application pipelines.
- Verified end-to-end pipeline execution.
- Resolved infrastructure and deployment issues.
- Verified application and monitoring recovery.
- Documented production-readiness recommendations.

**Status: Functional implementation completed**

---

## Detailed Sprint Documentation

Click on the respective sprint link to view the detailed implementation,
configuration, commands, screenshots, troubleshooting and validation results.

| Sprint | Description | Documentation |
|---|---|---|
| Sprint 1 | Dockerization and Amazon ECR | [Sprint 1 README](Readme_files/Sprint1-and-Sprint2/README.md) |
| Sprint 2 | Terraform Infrastructure and Amazon EKS | [Sprint 2 README](Readme_files/Sprint1-and-Sprint2/README.md) |
| Sprint 3 | Ansible Configuration Management | [Sprint 3 README](Readme_files/Sprint3-and-Sprint4/README.md) |
| Sprint 4 | Jenkins CI/CD and Kubernetes Deployment | [Sprint 4 README](Readme_files/Sprint3-and-Sprint4/README.md) |
| Sprint 5 | Prometheus, Grafana, Alerting and LoadBalancer | [Sprint 5 README](Readme_files/Sprint5-and-Sprint6/README.md) |
| Sprint 6 | Automated Testing and Production Readiness | [Sprint 6 README](Readme_files/Sprint5-and-Sprint6/README.md) |

---

---

## AWS Infrastructure

| Resource | Configuration |
|---|---|
| AWS Region | ap-southeast-2 |
| EKS Cluster | seema-shopnow-eks |
| EKS Managed Node Group | seema-shopnow-nodes |
| Worker Instance Type | t3.small |
| Worker Nodes During Testing | 2 |
| Worker Operating System | Amazon Linux 2023 |
| Container Runtime | containerd |
| Jenkins Server | shopnow-jenkins-server |
| Jenkins Instance Type | c7i-flex.large |
| Application Namespace | seema-shopnow |
| Monitoring Namespace | monitoring |
| Database Storage | Amazon EBS |
| Terraform State | Amazon S3 |

---

## Jenkins Pipeline Automation

The project implements three integrated Jenkins jobs.

| Jenkins Job | Responsibility |
|---|---|
| shop-now2 | Main application CI/CD pipeline |
| ShopNow-Terraform-Pipeline | Infrastructure provisioning |
| shopnow-ansible | Server configuration management |

### Main Pipeline Workflow

1. Checkout source code from GitHub.
2. Prepare Docker image tags.
3. Validate backend syntax.
4. Authenticate with Amazon ECR.
5. Build and push frontend image.
6. Build and push backend image.
7. Build and push admin image.
8. Optionally execute Terraform and Ansible pipelines.
9. Connect to Amazon EKS.
10. Deploy Kubernetes application manifests.
11. Configure autoscaling.
12. Verify application deployments.
13. Execute application smoke tests.
14. Execute automated post-deployment validation.

Source code changes automatically trigger the main
pipeline through Jenkins SCM polling.

Infrastructure provisioning is controlled through
the PROVISION_INFRASTRUCTURE Boolean parameter.

### Successful Unified Pipeline Execution

| Pipeline | Build Number | Result |
|---|---:|---|
| Main CI/CD Pipeline | 63 | SUCCESS |
| Terraform Pipeline | 7 | SUCCESS |
| Ansible Pipeline | 6 | SUCCESS |

---

## Automated Testing Results

| Test Category | Total Tests | Passed | Failed |
|---|---:|---:|---:|
| Application Testing | 4 | 4 | 0 |
| Deployment Testing | 11 | 11 | 0 |
| Infrastructure Testing | 8 | 8 | 0 |
| Monitoring Testing | 10 | 10 | 0 |
| **Total** | **33** | **33** | **0** |

**Overall Result: SUCCESS – 33/33 automated checks passed.**

Execute the complete automated test suite from the
project root with the AWS infrastructure running:

```bash
bash tests/run-all-tests.sh
```

Manual functional testing also validated product browsing,
cart management, checkout, invoice generation, admin
analytics and order status updates.

---

## Monitoring and Alerting

The monitoring implementation provides visibility into:

- Application request rates.
- HTTP error rates.
- Application response latency.
- Backend CPU and memory utilization.
- Kubernetes infrastructure metrics.
- Jenkins availability.
- Jenkins node build activity.
- Jenkins queue size.
- Active alerts.

Prometheus collects metrics, Grafana provides dashboard
visualization and Alertmanager delivers email notifications.

Jenkins also sends email notifications when pipeline
execution fails.

---

## Repository Structure

```text
shopNow/
├── frontend/
├── backend/
├── admin/
├── terraform/
├── ansible/
├── kubernetes/
│   ├── k8s-manifests/
│   └── monitoring/
├── tests/
│   ├── test-application.sh
│   ├── test-deployment.sh
│   ├── test-infrastructure.sh
│   ├── test-monitoring.sh
│   └── run-all-tests.sh
├── Readme_files/
│   ├── Sprint1-and-Sprint2/
│   │   └── README.md
│   ├── Sprint3-and-Sprint4/
│   │   └── README.md
│   └── Sprint5-and-Sprint6/
│       └── README.md
├── Jenkinsfile
└── README.md
```

---

## Security Implementation

- IAM-based AWS resource access.
- Restricted Jenkins security group access.
- Private Kubernetes services.
- Encrypted and versioned Terraform state storage.
- Kubernetes Secrets for monitoring credentials.
- Private Jenkins monitoring through VPC peering.
- Jenkins agent credential replacement.
- Removal of the temporary public LoadBalancer after testing.

Sensitive credentials must not be committed to GitHub.

---

## AWS Cost Optimization

The project was implemented with a maximum total
AWS budget target of USD 90.

Cost optimization measures include:

- Using small EKS worker instances.
- Scaling worker nodes to zero during inactivity.
- Stopping Jenkins EC2 when not required.
- Removing temporary LoadBalancer resources.
- Limiting Prometheus data retention.
- Avoiding unnecessary monitoring storage.
- Reusing existing infrastructure.

The EKS control plane and retained storage resources
may continue to incur charges even when worker nodes
and Jenkins are stopped.

---

## Production Readiness and Future Enhancements

The project successfully demonstrates a functional
end-to-end DevOps implementation.

Recommended production enhancements include:

- Increase worker-node capacity.
- Implement cluster autoscaling.
- Restore rolling deployments and storage-controller redundancy.
- Implement highly available MongoDB.
- Configure database-aware readiness checks.
- Enable HTTPS and TLS encryption.
- Implement permanent secured ingress.
- Enable persistent monitoring storage.
- Strengthen IAM least-privilege policies.
- Fully automate VPC peering using Terraform.
- Implement automated security and vulnerability scanning.
- Expand business-transaction and performance testing.
- Validate a complete pipeline run on the replacement Jenkins agent.
- Conduct formal stakeholder acceptance testing.

The current environment is suitable for a functional
capstone demonstration. Further improvements are required
for unrestricted production deployment.

---

## Project Achievements

| Deliverable | Result |
|---|---|
| Docker Containerization | Completed |
| Amazon ECR Integration | Completed |
| Terraform Infrastructure Automation | Completed |
| Ansible Jenkins Configuration | Completed |
| Jenkins CI/CD | Completed |
| Amazon EKS Deployment | Completed |
| Horizontal Pod Autoscaling | Verified |
| LoadBalancer External Access | Verified |
| Prometheus Monitoring | Verified |
| Grafana Dashboards | Verified |
| Email Alert Notifications | Verified |
| Automated Testing | 33/33 Passed |
| Unified Pipeline Execution | Successful |
| Application Recovery | Verified |
| Production Readiness Assessment | Documented |

---

## Conclusion

The ShopNow DevOps Capstone Project demonstrates the
successful integration of cloud infrastructure,
containerization, configuration management, CI/CD,
Kubernetes orchestration, monitoring, alerting and
automated validation.

The unified pipeline successfully executed Terraform,
Ansible, application deployment and post-deployment
validation, with all 33 automated checks passing.

The project establishes a strong foundation for
scalable, reliable and automated application delivery.

---

## Author

**Seema Kanwar**

DevOps Capstone Project – ShopNow

**Completion:** December 2026

**Project Status:** Functional implementation completed;
production enhancements documented.

