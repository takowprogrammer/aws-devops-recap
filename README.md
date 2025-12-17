# AWS DevOps Recap Exercise (AWS Native Edition)

Welcome to your DevOps refresh exercise! 🚀

## Goal
Build a strict "AWS Native" CI/CD pipeline.
**CodeCommit → CodePipeline → CodeBuild → Elastic Beanstalk**.

## Prerequisites
- Docker installed and running.
- **NO** local AWS CLI, Terraform, or Git configuration needed (we use the container).
- **AWS Credentials**: access key and secret key from your AWS account (AdministratorAccess recommended for the lab).

## Structure
- `app/`: Python Flask app + `buildspec.yml` (CI instructions).
- `infra/`: Terraform for Beanstalk, Pipeline, Repos.
- `tools/`: Dockerized Access (AWS CLI, Terraform, Git).

---

## Step 0: Setup Credentials

Before running the tools, you must provide your AWS credentials to the container.
Create a file named `.env` in the root folder (`aws-devops-recap/.env`) with the following content:

```ini
AWS_ACCESS_KEY_ID=AKIAxxxxxxxxxxxx
AWS_SECRET_ACCESS_KEY=xxxxxxxxxxxxxxxxxxxxxxxx
AWS_DEFAULT_REGION=us-east-1
```
*(Replace with your actual keys)*

---

## Step 1: Infrastructure (45 min)

1.  **Start Tools**:
    ```bash
    docker compose --env-file .env -f tools/docker-compose.yml build
    ```
    *If this fails, ensure Docker Desktop is running!*

2.  **Initialize Terraform**:
    Downloads the AWS providers.
    ```bash
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint terraform -w //workspace/infra tools init
    ```

3.  **Apply Infrastructure**:
    Creates the ECR Repo, CodeCommit Repo, Beanstalk, and Pipeline.
    ```bash
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint terraform -w //workspace/infra tools apply
    ```
    - **Type `yes`** when prompted.
    - **Wait**: This takes ~15-20 mins (Beanstalk provisioning).
    - **Save Outputs**: At the end, copy the `codecommit_repository_clone_url_http`.

---

## Step 2: The Pipeline (45 min)

Now we push our code to CodeCommit to trigger the pipeline.

1.  **Configure Git (inside container)**:
    We use the container to avoid local credential setup.
    ```bash
    # 1. Set credential helper
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools config credential.helper '!aws codecommit credential-helper $@'
    # 2. Use HTTP path
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools config credential.UseHttpPath true
      
    # 3. Initialize Git repo
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools init
    ```

2.  **Push Code**:
    Be specific about the branch name (`master` triggers the pipeline).
    ```bash
    # 1. Add Remote (Replace URL with your output from Step 1)
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools remote add aws https://git-codecommit.us-east-1.amazonaws.com/v1/repos/devops-recap-app
    
    # 2. Add files and commit
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools add .
      
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools commit -m "Initial commit"

    # 3. Push
    docker compose --env-file .env -f tools/docker-compose.yml run --rm --entrypoint git -w //workspace tools push aws master
    ```

---

## Step 3: Verify & Debug (30 min)

1.  **Console**: Go to **AWS CodePipeline** in the AWS Console.
    - Watch the pipeline turn green (Source -> Build -> Deploy).
2.  **Debug**:
    - If Build fails: Check **CodeBuild** logs.
    - If Deploy fails: Check **Elastic Beanstalk** events.
3.  **App**: 
    - Go to **Elastic Beanstalk** -> Environments.
    - Click the URL (e.g., `devops-recap-app-env.xxx.us-east-1.elasticbeanstalk.com`).
    - You should see "Hello from AWS App Runner!" (or similar text, update `app.py` if you want!).

---

## Step 4: Cleanup

**CRITICAL**: Destroy resources to avoid being charged.
```bash
docker compose --env-file .env -f tools/docker-compose.yml run --rm -w //workspace/infra tools terraform destroy
```
