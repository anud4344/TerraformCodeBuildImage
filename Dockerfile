FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN set -eux; \
  dnf -y install unzip jq yum-utils shadow-utils tar gzip awscli findutils && \
  dnf clean all

ARG TERRAFORM_VERSION=1.14.7
RUN curl -fsSL -o /tmp/terraform.zip \
"https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" \
&& unzip /tmp/terraform.zip -d /usr/local/bin \
&& rm -f /tmp/terraform.zip \
&& terraform -version

ENTRYPOINT ["/bin/bash", "-lc"]
