[← Back to Main README](../../README.md)

# ShopNow – DevOps Capstone Project
## Sprint 1 & Sprint 2 Documentation

**Project:** ShopNow – MERN Stack E-Commerce Application  
**Cloud Provider:** Amazon Web Services (AWS)  
**AWS Region:** `ap-southeast-2` (Sydney)  
**GitHub Repository:** https://github.com/KrSeema/Capstone-ShopNow  
**Branch:** `main`  
**Kubernetes Namespace:** `seema-shopnow`

---

# 1. Project Overview

ShopNow is a MERN-stack e-commerce application consisting of three application components:

- Frontend – React application
- Backend – Node.js and Express API
- Admin – React-based administration application
- Database – MongoDB

The objective of this DevOps capstone project is to containerize the application, automate image building and publishing, provision cloud infrastructure using Terraform, and deploy the application on Amazon EKS using Kubernetes.

## 1.1 Technologies Used

| Category | Tools |
|---|---|
| Version Control | Git, GitHub |
| Frontend | React |
| Backend | Node.js, Express |
| Database | MongoDB |
| Containerization | Docker, Docker Compose |
| Container Registry | Amazon ECR |
| CI/CD | Jenkins |
| Cloud Platform | AWS |
| Infrastructure as Code | Terraform |
| Container Orchestration | Kubernetes, Amazon EKS |
| CLI Tools | AWS CLI, kubectl |

## 1.2 Deployment Architecture

The project follows this deployment workflow:

```text
Developer
    |
    v
GitHub Repository
    |
    v
Jenkins CI Pipeline
    |
    v
Docker Image Build
    |
    v
Amazon ECR
    |
    v
Amazon EKS
    |
    v
Kubernetes Deployments
    |
    +---- Frontend
    |
    +---- Backend
    |
    +---- Admin
    |
    +---- MongoDB
```

---

# 2. Sprint 1 – Docker, Amazon ECR and Jenkins CI

## 2.1 Objective

The objective of Sprint 1 was to containerize the ShopNow application, publish Docker images to Amazon ECR, configure Jenkins and automate the Docker image build and push process using a CI pipeline.

## 2.2 Application Containerization

Dockerfiles were configured for the following components:

- Frontend
- Backend
- Admin

Docker Compose was used during local development to manage application containers.

The Docker images were built with the application-specific configuration and username-based URL paths.

The application username configuration used:

- Frontend path: `/seema/`
- Admin path: `/seema-admin/`
- Backend API path: `/seema/api`

Local application testing was performed using:

`http://localhost:3000/seema/`

## 2.3 Amazon ECR Configuration

Three repositories were created in Amazon Elastic Container Registry.

| Repository | Purpose |
|---|---|
| `seema-shopnow/frontend` | Frontend image |
| `seema-shopnow/backend` | Backend image |
| `seema-shopnow/admin` | Admin image |

**AWS Region:** `ap-southeast-2`

The images were successfully pushed to ECR.

Verified image tags included:

- `v1`
- `24d63f1`

![AWS ECR](../../screenshots/AWS-ECR-Repositories.png)

## 2.4 Jenkins Server Setup

A dedicated EC2 instance was created to host Jenkins.

| Configuration | Value |
|---|---|
| Instance name | shopnow-jenkins-server |
| Instance type | c7i-flex.large |
| Operating System | Ubuntu 24.04 |
| Java | Java 21 |
| Jenkins | 2.580.3 |
| Docker | 29.10.1 |
| Docker Compose | 5.8.0 |
| AWS CLI | 2.42.4 |
| Root volume | 20 GiB gp3 |

An IAM role and instance profile were configured to provide the Jenkins server with AWS permissions.

The Jenkins user was added to the Docker group.

Required tools and plugins were installed to support Git integration, pipeline execution, Docker builds and AWS ECR authentication.

## 2.5 Jenkins CI Pipeline

A Jenkins pipeline was configured using the `Jenkinsfile` stored in the GitHub repository.

The pipeline contains the following stages:

1. Checkout – retrieves source code from GitHub.
2. Prepare Image Tags – generates a Git commit-based image tag.
3. ECR Login – authenticates Jenkins with Amazon ECR.
4. Build and Push Frontend – builds and pushes the frontend image.
5. Build and Push Backend – builds and pushes the backend image.
6. Build and Push Admin – builds and pushes the admin image.

The pipeline successfully completed and pushed all three Docker images to their respective ECR repositories.

![Jenkin Job](../../screenshots/JenkinJob.png)

![Jenkin Jbb](../../screenshots/JenkinJob2.png)

## 2.6 Sprint 1 Validation

The following activities were verified:

- Docker images built successfully.
- Local application containers tested.
- Amazon ECR repositories created.
- Docker images pushed to ECR.
- Jenkins installation completed.
- GitHub repository integration configured.
- Jenkins pipeline executed successfully.
- All three application images published to ECR.

**Sprint 1 Result:** Completed successfully.

---

# 3. Sprint 2 – Terraform and Amazon EKS Deployment

## 3.1 Objective

The objective of Sprint 2 was to provision AWS infrastructure using Terraform and deploy the ShopNow application on Amazon Elastic Kubernetes Service (EKS).

The Docker images published during Sprint 1 were reused for Kubernetes deployments.

## 3.2 Terraform Setup

Terraform was used to provision and manage the AWS infrastructure.

Terraform version: `1.16.3`

Project directory:

`~/Capstone/shopNow/terraform`

The Terraform configuration was organized into the following files:

| File | Purpose |
|---|---|
| `providers.tf` | AWS provider configuration |
| `variables.tf` | Input variables |
| `main.tf` | Main infrastructure configuration |
| `networking.tf` | Network configuration |
| `security.tf` | Security groups and access configuration |
| `eks.tf` | EKS cluster and node group configuration |

## 3.3 Terraform Remote State

An Amazon S3 bucket was configured for remote Terraform state storage.

| Setting | Configuration |
|---|---|
| Bucket | `seema-shopnow-tfstate-495504746163` |
| Region | `ap-southeast-2` |
| State key | `shopnow/terraform.tfstate` |
| Encryption | Enabled |
| Versioning | Enabled |
| Public access | Blocked |
| State locking | S3 lockfile |

This configuration helps maintain centralized Terraform state and supports state locking.

![AWS Terraorm State Locking](../../screenshots/AWS-S3-Terraform-State.png)

## 3.4 Terraform Validation

The following commands were used during infrastructure validation:

```bash
terraform fmt -recursive
terraform init
terraform validate
terraform plan
```
![Terraform](../../screenshots/terraform_init.png)

![Terraform](../../screenshots/terraform_validate.png)

![Terraform](../../screenshots/terraform_plan.png)


Terraform validation completed successfully.

The final reviewed Terraform plan showed:

- 27 resources to add
- 0 resources to change
- 0 resources to destroy

The infrastructure was subsequently provisioned using Terraform.

### 3.4.1 Terraform Apply

After reviewing and validating the Terraform plan, the
infrastructure was provisioned using the following command:

```bash
terraform apply
```

Terraform successfully provisioned the AWS infrastructure,
including the VPC, public and private subnets, route tables,
Internet Gateway, IAM roles, Amazon EKS cluster and managed
node group.

Successful infrastructure provisioning is demonstrated
by the AWS VPC, EKS cluster and managed node group
screenshots below.

Subsequent automated Terraform Apply execution is
documented in the Sprint 5 and Sprint 6 README.

![Terraform Apply](../../screenshots/terraform_apply.png)


The Terraform state was maintained in the configured Amazon
S3 remote backend, enabling consistent infrastructure
management and subsequent automated provisioning through Jenkins.

## 3.5 Amazon EKS Cluster

An Amazon EKS cluster was created successfully.

| Configuration | Value |
|---|---|
| Cluster name | `seema-shopnow-eks` |
| Region | `ap-southeast-2` |
| Kubernetes version | 1.36 |
| Cluster status | ACTIVE |
| Endpoint access | Public and private |

The EKS cluster provides the managed Kubernetes control plane for the ShopNow application.

![AWS EKS](../../screenshots/AWS-EKS-Cluster.png)

## 3.6 Managed Node Group

A managed node group was configured for running Kubernetes workloads.

| Configuration | Value |
|---|---|
| Node group | `seema-shopnow-nodes` |
| Instance type | t3.small |
| Capacity type | ON_DEMAND |
| Desired capacity | 2 |
| Minimum capacity | 1 |
| Maximum capacity | 2 |
| Status | ACTIVE |

Both worker nodes were verified in Kubernetes and reported `Ready`.

Verification command:

```bash
kubectl get nodes -o wide
```

![AWS EKS](../../screenshots/AWS-EKS-NodeGroup.png)


## 3.6.1 Jenkins and EKS nodes

![AWS Running Instances](../../screenshots/EC2_Running.png)


## 3.7 Kubernetes Configuration

The Kubernetes manifests are maintained in:

`~/Capstone/shopNow/kubernetes/k8s-manifests`

The Kubernetes namespace used for the application is:

`seema-shopnow`

The following resources were deployed:

- Namespace
- Frontend Deployment and Service
- Backend Deployment and Service
- Admin Deployment and Service
- MongoDB StatefulSet and Service

## 3.8 Kubernetes Deployments

The frontend, backend and admin deployments were configured with two replicas each.

The application images are pulled from Amazon ECR.

The deployments use `imagePullPolicy: Always`.

Verified deployment status:

| Deployment | Ready Replicas | Status |
|---|---:|---|
| shopnow-frontend | 2/2 | Healthy |
| shopnow-backend | 2/2 | Healthy |
| shopnow-admin | 2/2 | Healthy |

Verification command:

```bash
kubectl get deployments -n seema-shopnow
```

![AWS DEployment Status](../../screenshots/AWS-Deployment-Status.png)

## 3.9 Kubernetes Services

The following Kubernetes services were created:

| Service | Type | Port |
|---|---|---:|
| frontend | ClusterIP | 80 |
| backend | ClusterIP | 5000 |
| admin | ClusterIP | 80 |
| mongo | Headless ClusterIP | 27017 |

These services enable internal communication between the application components.

Verification command:

```bash
kubectl get services -n seema-shopnow
```

## 3.10 MongoDB Connectivity

MongoDB was deployed using a StatefulSet and exposed through a headless Kubernetes service.

The backend was successfully connected to MongoDB.

Backend logs were checked to verify the database connection.

## 3.11 Application Testing

The frontend and admin applications were tested through Kubernetes port forwarding.

Frontend port forwarding:

```bash
kubectl port-forward svc/frontend 8080:80 -n seema-shopnow
```

The frontend was accessed locally through the forwarded port.

The products API was tested using:

```bash
curl -i http://localhost:8080/seema/api/products
```

The API returned product data, and products were successfully displayed in the application.

The admin application was also tested successfully.

## 3.12 Sprint 2 Validation

The following checks were completed successfully:

- Terraform configuration formatted and validated.
- Terraform infrastructure provisioned.
- EKS cluster status verified as ACTIVE.
- Managed node group status verified as ACTIVE.
- Both Kubernetes worker nodes verified as Ready.
- Application deployments verified with 2/2 replicas.
- Kubernetes services verified.
- MongoDB connectivity verified.
- Frontend application tested.
- Admin application tested.
- Products API tested successfully.

**Sprint 2 Result:** Core infrastructure provisioning and Kubernetes application deployment completed successfully.

---

# 4. Evidence and Screenshots

Screenshots should be maintained in the project evidence directory.

Suggested structure:

```text
evidence/
├── sprint-1/
│   ├── docker-images.png
│   ├── ecr-repositories.png
│   ├── ecr-images.png
│   ├── jenkins-dashboard.png
│   └── jenkins-pipeline-success.png
│
└── sprint-2/
    ├── eks-cluster-status.png
    ├── kubernetes-deployments.png
```

The screenshots demonstrate the successful completion of the respective sprint activities.

---

# 5. Cost Management

Cost management was considered throughout the project.

The following practices were adopted:

- AWS resources were selected with cost awareness.
- No NAT Gateway was introduced.
- Jenkins EC2 instance is stopped when not required.
- ECR images are retained for project use.
- Temporary resources are removed after their use.
- EKS resources are monitored to control unnecessary running costs.

**Note:** EKS control plane, worker nodes, storage and other active AWS resources may incur charges even when application traffic is low. Resources should be monitored regularly.

---

# 7. Conclusion

Sprint 1 and Sprint 2 established the foundation for the ShopNow DevOps capstone project.

Sprint 1 successfully delivered Docker containerization, Amazon ECR image publishing and a Jenkins CI pipeline.

Sprint 2 successfully delivered Terraform-based AWS infrastructure provisioning, an active Amazon EKS cluster, managed Kubernetes worker nodes and deployment of the ShopNow frontend, backend, admin and MongoDB components.

Application testing confirmed that the frontend, admin application and products API were functioning correctly.

The next planned enhancement is Kubernetes Ingress implementation, followed by further automation, testing and final project documentation.

**Overall Status: Sprint 1 Completed | Sprint 2 Core Implementation Completed