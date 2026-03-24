# CodeBuild Image Publish Setup

This repo includes a workflow at `.github/workflows/push-codebuild-image.yml` that pushes your Docker image to ECR on every push to `main`.

## 1) Create ECR repository

```bash
aws ecr create-repository \
  --region <AWS_REGION> \
  --repository-name <ECR_REPOSITORY>
```

## 2) Create IAM role for GitHub OIDC

Use:
- Trust policy template: `.github/aws/oidc-role-trust-policy.json`
- Permission policy template: `.github/aws/ecr-push-policy.json`

Replace placeholders in trust policy:
- `<AWS_ACCOUNT_ID>`
- `<GITHUB_ORG>`
- `<GITHUB_REPO>`

## 3) Configure repo settings in GitHub

Set these in `Settings -> Secrets and variables -> Actions`:

- Variable: `AWS_REGION` (example: `us-east-1`)
- Variable: `ECR_REPOSITORY` (example: `codebuild/terraform`)
- Secret: `AWS_ROLE_TO_ASSUME` (full IAM role ARN for OIDC)

## 4) Trigger workflow

Push to `main` with Dockerfile/workflow changes, or run manual dispatch in Actions.

Image tags produced:
- `sha-<full_commit_sha>`
- `latest`

## 5) Point CodeBuild project to ECR image

Recommended: pin immutable tag or digest.

```bash
aws codebuild update-project \
  --region <AWS_REGION> \
  --name <CODEBUILD_PROJECT_NAME> \
  --environment "type=LINUX_CONTAINER,image=<AWS_ACCOUNT_ID>.dkr.ecr.<AWS_REGION>.amazonaws.com/<ECR_REPOSITORY>:sha-<commit_sha>,computeType=BUILD_GENERAL1_MEDIUM,privilegedMode=false,imagePullCredentialsType=CODEBUILD"
```

If your project already has more environment fields, use `aws codebuild batch-get-projects` first and keep existing values unchanged.
