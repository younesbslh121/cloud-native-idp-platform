<div align="center">

<h1>Platform Engineering | BACK Stack</h1>

_A ready-to-use environment for modern platform engineering experimentation, combining (B)ackstage, (A)rgoCD, (C)rossplane, and (K)yverno — now provisioning **real AWS resources** via Free Tier! 🚀_

<figure>
  <img src="./.docs/cover.png" alt="Interfaces and Capabilities of a Development Platform">
  <figcaption>
    <h6>
      <i>
        Interfaces and Capabilities of a Development Platform. Source: CLOUD NATIVE COMPUTING FOUNDATION. Platforms whitepaper. Available at: <a target="_blank" href="https://tag-app-delivery.cncf.io/whitepapers/platforms/#capabilities-of-platforms">https://tag-app-delivery.cncf.io/whitepapers/platforms/#capabilities-of-platforms</a>.
      </i>
    </h6>
  </figcaption>
</figure>

> _🚧 Under construction 🚧_

</div>

## Summary

- [Motivation ✨](#motivation-)
- [Stack](#stack)
- [Prerequisites](#prerequisites)
- [Up \& Running](#up--running)
  - [Troubleshooting](#troubleshooting)
  - [Accessing Applications](#accessing-applications)
- [Architecture](#architecture)
- [AWS Free Tier Limits](#aws-free-tier-limits)
- [Roadmap 🚧](#roadmap-)
- [How to Contribute](#how-to-contribute)

## Motivation ✨

**Platform Engineering** requires integrating multiple tools to provide developers with a seamless and efficient experience. Building an **Internal Developer Platform (IDP)** involves solutions for automation, infrastructure provisioning, access control, observability, and continuous delivery workflows, which makes it challenging for both beginners and experienced teams.

Tools like **Backstage, Crossplane, and ArgoCD** are commonly used to create a unified developer experience, but experimenting with and understanding how they work together can be hard without a properly configured environment. Each technology brings its own concepts and abstraction layers, making the learning and implementation process fragmented.

This project was created to provide a **functional and reproducible stack**, enabling hands-on exploration of platform engineering with **real AWS resources** (Free Tier). Unlike local emulators, this setup provisions actual cloud infrastructure, giving you production-like experience.

With this stack, you can:

- ✅ Quickly test integration between Backstage, Crossplane, and ArgoCD.
- ✅ Provision real AWS resources (SQS, S3, DynamoDB, SNS) via self-service.
- ✅ Understand the challenges and benefits of each tool.
- ✅ Create and modify infrastructure compositions using GitOps.
- ✅ Enforce policies with Kyverno to stay within Free Tier limits.

If you're interested in platform engineering and want to explore how these tools fit together, this repository is a great place to start! 🚀

## Stack

This repository brings together essential tools to build and experiment with an **Internal Developer Platform (IDP)**. Below is a brief description of each component:

- **Backstage**: An open-source developer portal created by Spotify, designed to unify tools, services, and documentation into a single interface. It provides a **service catalog**, allowing teams to organize and discover APIs, infrastructure, and documentation centrally, promoting standardization and development efficiency.

- **ArgoCD**: A GitOps continuous delivery controller for Kubernetes, responsible for managing and syncing applications defined via Git-based manifests.

- **Crossplane**: A Kubernetes-native infrastructure provisioning tool that enables declarative cloud and on-prem resource management via **Compositions**. In this project, Crossplane provisions **real AWS resources** including SQS queues, S3 buckets, DynamoDB tables, and SNS topics.

- **Kyverno**: A policy engine for Kubernetes that enables enforcement and validation of compliance and security rules in clusters. Policies enforce Free Tier limits and security best practices.

- **AWS (Free Tier)**: Real AWS cloud resources provisioned via Crossplane. The platform supports SQS, S3, DynamoDB, and SNS services within Free Tier limits.

- **Crossview**: A web-based UI for visualizing and managing Crossplane resources. It provides an intuitive interface to explore XRDs, Compositions, and Claims, helping users understand the control plane structure and accelerate troubleshooting.

- **Helm**: A package manager for Kubernetes that simplifies deploying complex applications using reusable _charts_.

- **kind** (Kubernetes in Docker): A tool for running local Kubernetes clusters using Docker containers, ideal for testing and development.

- **kubectl**: The official Kubernetes command-line tool (CLI) for interacting with clusters, applying configurations, and managing resources.

## Prerequisites

Make sure the following dependencies are installed before running any commands:

- [`kind`](https://kind.sigs.k8s.io/docs/user/quick-start/) (version v0.27.0 or higher);
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/) (version v1.32.2 or higher);
- [`argocd`](https://argo-cd.readthedocs.io/en/stable/cli_installation/) (version v2.14.2 or higher);
- [`helm`](https://helm.sh/docs/intro/install/) (version v3.17.1 or higher);
- [`yq`](https://github.com/mikefarah/yq) (version v4.45.1 or higher);
- [Docker](https://docs.docker.com/engine/install/) (version 27.4.0 or higher);
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) (version 2.x) — for verifying resources.

> _⚠️ Installation of these basic tools is not covered here as it varies by operating system. The following scripts assume you have each one properly set up._

Before proceeding, make sure you have also completed the following steps:

1. **Fork this repository** to your GitHub account.
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/<your-username>/<repository-name>.git
   cd <repository-name>
   ```
3. **Create a `.env` file** at the root of the project based on the provided `.env.example`:
   ```bash
   cp .env.example .env
   ```
4. **Generate a GitHub Personal Access Token** with full `repo` permissions by visiting [https://github.com/settings/tokens/new](https://github.com/settings/tokens/new).
   ![https://github.com/settings/tokens/new](.docs/github-com-settings-tokens-new.png)
5. **Configure your AWS credentials**: Create an IAM user with programmatic access and add the Access Key ID and Secret Access Key to your `.env` file.
6. **Update the `.env` file** with your generated GitHub token and AWS credentials.

> 💡 The GitHub token will be used to open pull requests in the repository and to read the catalog file for loading into Backstage.

> ⚠️ **Never commit your `.env` file** — it contains sensitive credentials. It is already in `.gitignore`.

## Up & Running

This project uses a Makefile to simplify environment setup and teardown. Follow the steps below to get started.

To set up the environment, run:

```sh
make up
```

This command will:

- Check if required dependencies are installed.
- Create a Kubernetes cluster named `platform` (if it does not already exist).
- Run bootstrap scripts for Crossplane, Crossview, and ArgoCD.
- Configure Crossplane to provision real AWS resources.

To tear down the environment, run:

```sh
make down
```

This command will:

- Check if required dependencies are installed.
- Delete the Kubernetes `platform` cluster if it exists.

> ⚠️ **Note:** Running `make down` will NOT delete the AWS resources already provisioned. To clean up AWS resources, delete the Crossplane claims first: `kubectl delete xqueueclaim,xbucketclaim,xnosqltableclaim,xnotificationclaim,xfunctionclaim --all`

### Troubleshooting

If you encounter issues, ensure that:

- All required binaries are installed and available in your system `PATH`.
- The `kind` clusters are running before applying any `kubectl` instructions.
- Your AWS credentials are valid and the IAM user has the necessary permissions.

For additional help, refer to the documentation links in the prerequisites section.

### Accessing Applications

Applications are exposed via `nohup` + `kubectl port-forward`.

| Application | Address                                        | Notes                                                |
| ----------- | ---------------------------------------------- | ---------------------------------------------------- |
| Backstage   | [http://localhost:3000](http://localhost:3000) | Enter as a Guest User.                               |
| Argo CD     | [http://localhost:8080](http://localhost:8080) | Username: `admin` <br/> Password: `12345678`         |
| Crossview   | [http://localhost:3001](http://localhost:3001) | -                                                    |

## Architecture

Below is a high-level architecture diagram showing how the components interact:

![Architecture](.docs/high-level-architecture-current.png)

### Supported AWS Resources

| Resource | Crossplane XRD | Backstage Template | Kyverno Policy |
|----------|---------------|-------------------|----------------|
| SQS Queue | `XQueueClaim` | Create XQueue Claim | `validate-xqueue-fields` |
| S3 Bucket | `XBucketClaim` | Create S3 Bucket | `validate-xbucket-fields` |
| DynamoDB Table | `XNoSQLTableClaim` | Create DynamoDB Table | `validate-xnosqltable-fields` |
| SNS Topic | `XNotificationClaim` | Create SNS Topic | `validate-xnotification-fields` |
| Lambda Function | `XFunctionClaim` | Create Lambda Function | `validate-xfunction-fields` |

## AWS Free Tier Limits

This project is designed to stay within AWS Free Tier limits:

| Service | Free Tier Allowance | Our Usage |
|---------|-------------------|-----------|
| SQS | 1M requests/month | Test queues only |
| S3 | 5 GB, 20K GET, 2K PUT | Small test buckets |
| DynamoDB | 25 GB, 25 RCU/WCU | On-demand mode |
| SNS | 1M publishes/month | Test topics only |
| Lambda | 1M requests, 400K GB-s/month | 128-512 MB, max 30s timeout |

> ⚠️ **Always clean up resources** when you're done experimenting to avoid unexpected charges.

## Roadmap 🚧

This section outlines upcoming improvements and planned changes for this project:

- [ ] Add Lambda + API Gateway compositions for serverless workloads
- [ ] Add monitoring stack (Prometheus + Grafana) for cluster observability
- [ ] Add CloudWatch integration for AWS resource monitoring
- [ ] Reduce the responsibility of the `.bootstrap/**/up.sh` scripts
- [ ] Improve the Kyverno GitHub Action for PR-scoped validation
- [ ] Add cost alerting via AWS Budgets

## How to Contribute

I welcome contributions! 🎉

Before starting, please take a moment to review the [Contributing Guidelines](./CONTRIBUTING.md).
