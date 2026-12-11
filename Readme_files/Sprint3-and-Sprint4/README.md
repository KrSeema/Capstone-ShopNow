[← Back to Main README](../../README.md)

# ShopNow DevOps Capstone Project
## Sprint 3 & Sprint 4 – Configuration Management and CI/CD Automation

**Project:** ShopNow MERN E-Commerce Application  
**GitHub:** https://github.com/KrSeema/Capstone-ShopNow  
**AWS Region:** ap-southeast-2 (Sydney)  
**Kubernetes Namespace:** seema-shopnow  
**Implementation Status:** Completed  
**Completion Date:** 4 December 2026

---

## 1. Project Overview

This phase of the ShopNow DevOps Capstone focuses on configuration management using Ansible and end-to-end CI/CD automation using Jenkins, Docker, Amazon ECR and Amazon EKS.

The infrastructure provisioned during Sprint 2 was reused to implement automated server configuration, application deployment, health monitoring and horizontal pod autoscaling.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure provisioning |
| Ansible | Configuration management |
| Jenkins | CI/CD automation |
| GitHub | Source code management |
| Docker | Application containerisation |
| Amazon ECR | Container image registry |
| Amazon EKS | Kubernetes orchestration |
| Amazon EC2 | Jenkins server and EKS worker nodes |
| Amazon S3 | Terraform remote state |
| MongoDB | Application database |
| Kubernetes Metrics Server | Resource utilisation metrics |
| Kubernetes HPA | Automatic pod scaling |

# Sprint 3 – Configuration Management Using Ansible

## 3. Sprint 3 Objectives

- Develop Ansible playbooks for server configuration.
- Install and configure required dependencies.
- Implement AWS EC2 dynamic inventory.
- Create a Jenkins pipeline for Ansible execution.
- Integrate Terraform provisioning with Ansible configuration.
- Validate configuration management on AWS infrastructure.

## 4. Ansible Directory Structure

```text
ansible/
├── Jenkinsfile
├── inventory/
│   └── aws_ec2.yml
└── playbooks/
    ├── configure_server.yml
    ├── configure_worker.yml
    └── verify_server.yml
```

## 5. Dynamic Inventory Configuration

AWS EC2 dynamic inventory was implemented to discover the Jenkins EC2 server using AWS resource information instead of relying on hardcoded public IP addresses.

Configuration details:

| Parameter | Value |
|---|---|
| Inventory plugin | amazon.aws.aws_ec2 |
| AWS region | ap-southeast-2 |
| Jenkins instance name | shopnow-jenkins-server |
| Server inventory group | jenkins_server |
| Connection user | ubuntu |

Dynamic inventory reduces manual configuration changes when EC2 public IP addresses change.

### Inventory validation

```bash
cd ~/Capstone/shopNow/ansible

ansible-inventory -i inventory/aws_ec2.yml --graph
```

![AWS Ansible](../../screenshots/ansible_connect.png)

## 6. Ansible Playbooks

### 6.1 configure_server.yml

The server configuration playbook performs the following operations:

- Updates the APT package cache.
- Installs required system dependencies.
- Ensures the Docker service is running.
- Configures Docker group membership.
- Installs kubectl.
- Verifies Docker and kubectl availability.

Docker was already installed on the Jenkins server. The redundant Docker installation task was removed to prevent package conflicts and preserve the existing working installation.

### 6.2 configure_worker.yml

The worker configuration playbook was prepared for the EKS worker inventory group.

Amazon EKS managed node groups provide Kubernetes worker-node provisioning and bootstrap functionality.

The Jenkins server configuration and verification playbooks were the primary playbooks executed through the Sprint 3 automation pipeline. Separate execution of the worker configuration playbook is not claimed as a verified result.

### 6.3 verify_server.yml

The verification playbook validates the configured server and required tools after configuration management completes.

## 7. Ansible Validation and Execution

### Syntax validation

```bash
ansible-playbook \
  -i inventory/aws_ec2.yml \
  playbooks/configure_server.yml \
  --syntax-check
```

![AWS Ansible](../../screenshots/ansible_validate_syntax.png)

### Server configuration

```bash
ansible-playbook \
  -i inventory/aws_ec2.yml \
  playbooks/configure_server.yml
```

![AWS Ansible](../../screenshots/ansible_configure_server.png)

### Server verification

```bash
ansible-playbook \
  -i inventory/aws_ec2.yml \
  playbooks/verify_server.yml
```

These commands require an authorised AWS identity and appropriate connectivity to the target instance.

![AWS Ansible](../../screenshots/ansible_validate_server.png)


### Observed configuration result

```text
PLAY RECAP
ok=9
changed=2
unreachable=0
failed=0
```

The Ansible configuration playbook completed successfully without unreachable hosts or failed tasks.

## 8. Jenkins Ansible Pipeline

A dedicated Jenkins pipeline job was configured for configuration management.

**Job name:** shopnow-ansible

Pipeline workflow:

1. Checkout source code.
2. Check Ansible availability.
3. Discover EC2 infrastructure using dynamic inventory.
4. Validate Ansible playbooks.
5. Execute server configuration.
6. Verify server configuration.

Separating configuration management from application deployment improves maintainability and troubleshooting.

## 9. Terraform and Ansible Integration

The existing Terraform provisioning pipeline was integrated with the Ansible pipeline.

**Terraform job:** ShopNow-Terraform-Pipeline

The Terraform workflow includes:

- Environment validation.
- Terraform initialization.
- Formatting checks.
- Configuration validation.
- Infrastructure planning.
- Manual approval.
- Infrastructure apply.
- Ansible pipeline execution.

The following Jenkins pipeline instruction triggers the Ansible job after successful infrastructure provisioning:

```groovy
build job: 'shopnow-ansible', wait: true
```

### Integrated workflow

```text
Terraform Initialization
          |
Terraform Validation
          |
Terraform Plan
          |
Manual Approval
          |
Terraform Apply
          |
Trigger Ansible Pipeline
          |
Server Configuration
          |
Server Verification
```

### Integration testing results

| Jenkins job | Build | Result |
|---|---:|---|
| ShopNow-Terraform-Pipeline | #4 | SUCCESS |
| shopnow-ansible | #5 | SUCCESS |

The Terraform pipeline successfully triggered the downstream Ansible pipeline.

## 10. Sprint 3 Troubleshooting

| Issue | Resolution |
|---|---|
| Docker already installed | Removed redundant Docker installation task |
| Changing EC2 public IP | Implemented AWS dynamic inventory |
| AWS permission restrictions | Configured required IAM permissions for supported operations |
| Manual configuration dependency | Integrated Terraform and Ansible through Jenkins |
| Kubernetes access requirements | Configured and verified kubectl connectivity |

## 11. Sprint 3 Completion Status

| Requirement | Status |
|---|---|
| Ansible playbooks created | Completed |
| Dynamic inventory configured | Completed |
| Server configuration executed | Completed |
| Server verification | Passed |
| Jenkins Ansible pipeline | Completed |
| Terraform–Ansible integration | Passed |

# Sprint 4 – CI/CD Pipeline and Kubernetes Automation

## 12. Sprint 4 Objectives

- Implement a multi-stage Jenkins CI/CD pipeline.
- Automate Docker image builds.
- Push application images to Amazon ECR.
- Automate Kubernetes deployment to Amazon EKS.
- Configure application health checks.
- Implement horizontal pod autoscaling.
- Validate end-to-end deployment following a GitHub push.

## 13. CI/CD Architecture

```text
Developer
    |
Git Push
    |
GitHub Repository
    |
Jenkins SCM Polling
    |
Jenkins CI/CD Pipeline
    |
Jenkins Local Build Agent
    |
Application Testing
    |
Docker Image Build
    |
Amazon ECR
    |
Amazon EKS
    |
Kubernetes Deployments
    |
Frontend / Backend / Admin
    |
MongoDB
```

Kubernetes Metrics Server provides resource utilisation metrics to the Horizontal Pod Autoscaler.

## 14. Jenkins Pipeline Configuration

| Parameter | Value |
|---|---|
| Jenkins job | shop-now2 |
| Pipeline definition | Pipeline script from SCM |
| Git branch | main |
| Script path | Jenkinsfile |
| Build agent | shopnow-local-2 |
| AWS region | ap-southeast-2 |
| EKS cluster | seema-shopnow-eks |
| Kubernetes namespace | seema-shopnow |

The Jenkins controller runs on AWS EC2, while the connected local Jenkins agent executes application build and deployment stages.

## 15. Multi-Stage CI/CD Pipeline

The root Jenkinsfile was extended to include twelve stages.

| Stage | Description |
|---|---|
| Checkout | Retrieves source code from GitHub |
| Prepare Image Tags | Generates image tags from the Git commit SHA |
| Test - Backend Syntax | Validates backend JavaScript syntax |
| ECR Login | Authenticates Docker with Amazon ECR |
| Build and Push Frontend | Builds and publishes the frontend image |
| Build and Push Backend | Builds and publishes the backend image |
| Build and Push Admin | Builds and publishes the admin image |
| Connect to EKS | Configures Kubernetes connectivity |
| Deploy Application to EKS | Deploys Kubernetes resources and updated images |
| Configure Auto Scaling | Applies HPA configuration |
| Verify Deployment | Checks Kubernetes rollout status |
| Application Smoke Tests | Tests backend health and product API endpoints |

Docker registry logout is performed during the post-build cleanup.

## 16. Application Testing

Backend JavaScript syntax validation was implemented using a Node.js Docker container.

The frontend and admin Docker builds provide build-time compilation validation.

Application smoke tests validate:

```text
/api/health
/api/products
```

The smoke tests use Kubernetes port forwarding to access the backend service.

Observed pipeline output:

```text
Application smoke tests passed
Finished: SUCCESS
```

The implemented automated tests cover syntax, compilation, deployment readiness and API smoke testing. A comprehensive automated unit and integration test suite was not implemented during this sprint.

## 17. Amazon ECR Image Management

Three ECR repositories were used:

```text
seema-shopnow/frontend
seema-shopnow/backend
seema-shopnow/admin
```

Images are tagged using the Git commit short SHA and the version tag `v1`.

Git commit-based tagging provides traceability between source code and deployed application versions.

### Latest verified deployment

| Application | Image tag |
|---|---|
| Frontend | 732a505 |
| Backend | 732a505 |
| Admin | 732a505 |

All three application deployments were verified to use the latest automatically deployed commit.

## 18. Kubernetes Manifest Structure

```text
kubernetes/k8s-manifests/
├── namespace/
│   └── namespace.yaml
├── frontend/
│   ├── deployment.yaml
│   └── service.yaml
├── backend/
│   ├── deployment.yaml
│   └── service.yaml
├── admin/
│   ├── deployment.yaml
│   └── service.yaml
├── mongo/
│   ├── statefulset.yaml
│   └── service.yaml
└── hpa/
    └── hpa.yaml
```

## 19. Automated Kubernetes Deployment

The Jenkins pipeline performs the following deployment operations:

1. Connects to the EKS cluster.
2. Creates or updates the application namespace.
3. Applies MongoDB resources.
4. Waits for MongoDB readiness.
5. Applies application services.
6. Updates deployment images using the current Git commit tag.
7. Applies Horizontal Pod Autoscaler resources.
8. Verifies application rollout status.
9. Executes application smoke tests.

### EKS connectivity

```bash
aws eks update-kubeconfig \
  --name seema-shopnow-eks \
  --region ap-southeast-2
```

### Deployment verification

```bash
kubectl get deployments -n seema-shopnow
```

```bash
kubectl get pods -n seema-shopnow
```

```bash
kubectl get svc -n seema-shopnow
```

### Image version verification

```bash
kubectl get deployments -n seema-shopnow \
  -o custom-columns='NAME:.metadata.name,IMAGE:.spec.template.spec.containers[*].image'
```

![Image Verification](../../screenshots/image_version_verification.png)

## 20. Kubernetes Health Checks

Readiness and liveness probes are configured for the frontend, backend and admin deployments.

Readiness probes determine whether a container is ready to receive traffic.

Liveness probes determine whether a container remains healthy and should continue running.

The backend health endpoint is:

```text
/api/health
```

The pipeline also uses Kubernetes rollout verification to ensure successful application deployment.

## 21. Resource Requests and Limits

Resource requests and limits support predictable resource allocation and CPU-based autoscaling.

The backend deployment was updated with:

```yaml
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
  limits:
    cpu: "250m"
    memory: "256Mi"
```

The existing frontend and admin resource configurations were retained.

## 22. Kubernetes Metrics Server

Kubernetes Metrics Server was installed to provide CPU and memory utilisation metrics.

Metrics availability was verified using:

```bash
kubectl top nodes
```

```bash
kubectl top pods -n seema-shopnow
```

Metrics Server enables CPU-based Horizontal Pod Autoscaler operation.

![EKS Metric Server](../../screenshots/eks_metric_server.png)

## 23. Horizontal Pod Autoscaling

The HPA configuration is maintained in:

```text
kubernetes/k8s-manifests/hpa/hpa.yaml
```
![EKS HPA](../../screenshots/eks_hpa.png)

The autoscaling/v2 API was used.

| HPA | Minimum replicas | Maximum replicas | CPU target |
|---|---:|---:|---:|
| shopnow-frontend-hpa | 1 | 2 | 70% |
| shopnow-backend-hpa | 1 | 2 | 70% |
| shopnow-admin-hpa | 1 | 2 | 70% |

### HPA verification

```bash
kubectl get hpa -n seema-shopnow
```

## 24. HPA Load Testing

A temporary CPU-intensive process was executed inside the backend container for three minutes.

```bash
kubectl exec -n seema-shopnow \
  deployment/shopnow-backend -- \
  node -e 'const end=Date.now()+180000; while(Date.now()<end){}'
```

This test was performed in the capstone environment, not a production environment.

### Monitor autoscaling

```bash
kubectl get hpa shopnow-backend-hpa \
  -n seema-shopnow -w
```

### Actual test results

| Test phase | CPU utilisation | Backend replicas |
|---|---:|---:|
| Before load | 1% | 1 |
| During load | 125–127% | 2 |
| After load | 1% | 2 temporarily |
| After stabilisation | 1% | 1 |

Both backend pods were verified as Running and Ready during the scale-up test.

After CPU utilisation decreased, Kubernetes automatically reduced the backend replica count to one following the stabilisation period.

The CPU utilisation percentage is measured relative to the configured CPU request, which explains why utilisation can exceed 100%.

**HPA scale-up result:** PASSED

**HPA scale-down result:** PASSED

This test validates pod autoscaling, not automatic EC2 worker-node scaling.

## 25. Automatic GitHub CI/CD Trigger

SCM polling was configured in the Jenkinsfile.

```groovy
triggers {
    pollSCM('H/2 * * * *')
}
```

SCM polling checks the GitHub repository approximately every two minutes and triggers a pipeline when changes are detected.

This approach was selected because the Jenkins EC2 public IP address changes after instance restarts. It avoids the need for a permanent public webhook endpoint or additional infrastructure.

### Automatic trigger test

```bash
git commit --allow-empty \
  -m "Sprint 4: Verify automatic CI/CD trigger"

git push origin main
```

![EKS Automatic Trigger](../../screenshots/automatic_trigger.png)

### Actual Jenkins result

```json
{
  "number": 7,
  "building": false,
  "result": "SUCCESS",
  "causes": [
    "Started by an SCM change"
  ]
}
```

### Verified Git commit

```text
732a505
```

All three Kubernetes application deployments were verified to use images tagged `732a505`.

This confirms successful automatic CI/CD execution from GitHub push to Kubernetes deployment.

![EKS Automatic Trigger](../../screenshots/automatic_trigger.png)

## 26. Application Functional Testing

### Frontend access

```bash
kubectl port-forward svc/frontend \
  8080:80 -n seema-shopnow
```

Application URL:

```text
http://localhost:8080/seema/
```

### Admin access

```bash
kubectl port-forward svc/admin \
  8081:80 -n seema-shopnow
```

Application URL:

```text
http://localhost:8081/seema-admin/
```

### Functional validation

| Functionality | Result |
|---|---|
| Frontend application loading | Passed |
| Product listing | Passed |
| Adding products to cart | Passed |
| Checkout | Passed |
| Invoice generation | Passed |
| Viewing saved invoices | Passed |
| Cart clearing after checkout | Passed |
| Admin application access | Passed |
| Backend health endpoint | Passed |
| Backend product API | Passed |
| MongoDB application connectivity | Passed |

The application login functionality was deferred for further discussion and is not claimed as successfully tested.

## 27. Sprint 4 Troubleshooting

| Issue | Resolution |
|---|---|
| Backend CPU resource configuration missing | Added resource requests and limits |
| CPU metrics required for HPA | Installed and verified Metrics Server |
| Jenkins local agent disconnected | Reconnected the local Jenkins agent |
| Transient ECR DNS timeout | Subsequent successful pipeline execution confirmed recovery |
| Changing Jenkins public IP | Implemented SCM polling |
| Deployment image version tracking | Used Git commit SHA image tags |
| Delayed HPA scale-down | Allowed the Kubernetes stabilisation period to complete |

No permanent DNS configuration change was required following the successful pipeline execution.

## 28. Sprint 4 Completion Status

| Requirement | Status |
|---|---|
| Multi-stage CI/CD pipeline | Completed |
| Docker image builds | Passed |
| Amazon ECR image push | Passed |
| Automated EKS deployment | Passed |
| Health checks | Passed |
| Application smoke tests | Passed |
| HPA scale-up | Passed |
| HPA scale-down | Passed |
| Automatic SCM trigger | Passed |
| Latest deployed image verification | Passed |
| End-to-end CI/CD automation | Completed |

# AWS Cost Optimisation and Resource Management

## 29. Cost Optimisation Strategy

The project follows a maximum AWS expenditure target of USD 90 across all six sprints.

Cost optimisation measures include:

- Reusing existing AWS infrastructure.
- Avoiding unnecessary NAT Gateway expenditure.
- Using a local Jenkins build agent.
- Limiting application replica counts.
- Scaling EKS worker nodes to zero outside working sessions.
- Stopping Jenkins EC2 when not required.
- Retaining ECR images and Terraform state.
- Avoiding unnecessary infrastructure recreation.

## 30. EKS Worker Node Shutdown

After completing Sprint 4 testing, the managed node group was scaled to zero.

```bash
aws eks update-nodegroup-config \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --scaling-config minSize=0,maxSize=2,desiredSize=0 \
  --region ap-southeast-2
```

### Wait for node group update

```bash
aws eks wait nodegroup-active \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --region ap-southeast-2
```

### Verify scaling configuration

```bash
aws eks describe-nodegroup \
  --cluster-name seema-shopnow-eks \
  --nodegroup-name seema-shopnow-nodes \
  --region ap-southeast-2 \
  --query 'nodegroup.{Status:status,Scaling:scalingConfig}'
```

### Actual result

```json
{
  "Status": "ACTIVE",
  "Scaling": {
    "minSize": 0,
    "maxSize": 2,
    "desiredSize": 0
  }
}
```

The live node group capacity was reduced without destroying the EKS cluster.

## 31. Jenkins EC2 Shutdown

```bash
aws ec2 stop-instances \
  --instance-ids i-0922e19f8e46cdb3e \
  --region ap-southeast-2
```

### Shutdown verification

```bash
aws ec2 wait instance-stopped \
  --instance-ids i-0922e19f8e46cdb3e \
  --region ap-southeast-2
```

Actual confirmation:

```text
Jenkins EC2 successfully stopped
```

## 32. Final AWS Resource Status

| Resource | Status |
|---|---|
| Jenkins EC2 | Stopped |
| EKS worker node desired capacity | 0 |
| EKS control plane | Active |
| ECR repositories | Retained |
| Terraform S3 state | Retained |
| Persistent storage | Retained |

EKS control plane, retained EBS storage, ECR storage and other applicable AWS charges may continue.

The manual node group scale-down changes the live AWS scaling configuration. Terraform configuration should be reviewed before the next apply because it may restore the configured worker-node capacity.

# Project Evidence and Documentation

## 33. Sprint 3 Screenshot Checklist

- [ ] Ansible dynamic inventory output.
- [ ] Ansible syntax validation.
- [ ] Successful Ansible playbook execution.
- [ ] Ansible server verification.
- [ ] Successful Jenkins Ansible pipeline.
- [ ] Successful Terraform pipeline.
- [ ] Terraform triggering the downstream Ansible job.

## 34. Sprint 4 Screenshot Checklist

- [ ] Jenkins multi-stage pipeline.
- [ ] Successful Docker image builds.
- [ ] Amazon ECR image repositories.
- [ ] Kubernetes deployments and pods.
- [ ] Frontend application.
- [ ] Product listing and shopping cart.
- [ ] Checkout and generated invoice.
- [ ] Admin application.
- [ ] Application smoke test success.
- [ ] Kubernetes Metrics Server output.
- [ ] HPA scale-up at 125% CPU utilisation.
- [ ] Two healthy backend pods.
- [ ] HPA scale-down to one replica.
- [ ] Jenkins Build #7 success.
- [ ] SCM change trigger confirmation.
- [ ] Latest deployed image tag 732a505.
- [ ] EKS node group desired capacity zero.
- [ ] Jenkins EC2 stopped confirmation.

## 35. Security Considerations

- AWS IAM permissions are used for infrastructure and deployment operations.
- Terraform remote state is stored in an encrypted S3 backend.
- Jenkins authentication is required for pipeline administration.
- Jenkins API tokens, AWS credentials, SSH private keys and agent secrets must not be committed to GitHub.
- Application validation uses Kubernetes port forwarding.
- Docker registry authentication is cleared after pipeline execution.

## 36. Conclusion

Sprint 3 successfully implemented Ansible-based configuration management and integrated Terraform provisioning with Jenkins-driven server configuration.

Sprint 4 successfully implemented an automated CI/CD pipeline integrating GitHub, Jenkins, Docker, Amazon ECR and Amazon EKS.

Application deployment, health checks, smoke testing, horizontal pod autoscaling and automatic Git push-based deployment were successfully validated.

The final automatically deployed application version was verified using Git commit tag `732a505`.

AWS compute resources were subsequently scaled down or stopped to minimise expenditure while preserving infrastructure, application images and project state for subsequent sprints.

**Sprint 3 Technical Status: COMPLETED**

**Sprint 4 Technical Status: COMPLETED**
