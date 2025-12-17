FROM hashicorp/terraform:latest

# Install AWS CLI
RUN apk add --no-cache python3 py3-pip aws-cli git

WORKDIR /workspace

ENTRYPOINT ["/bin/sh", "-c"]
