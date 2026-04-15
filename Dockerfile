FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN set -eux; \
  dnf -y install unzip jq yum-utils shadow-utils tar gzip awscli findutils \
    gcc make openssl-devel bzip2-devel libffi-devel zlib-devel xz-devel wget; \
  dnf clean all

ARG PYTHON_VERSION=3.13.3
RUN set -eux; \
  cd /tmp; \
  wget -q https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz; \
  tar -xzf Python-${PYTHON_VERSION}.tgz; \
  cd Python-${PYTHON_VERSION}; \
  ./configure --enable-optimizations; \
  make -j"$(nproc)"; \
  make altinstall; \
  /usr/local/bin/python3.13 --version; \
  rm -rf /tmp/Python-${PYTHON_VERSION} /tmp/Python-${PYTHON_VERSION}.tgz

ARG TERRAFORM_VERSION=1.14.7
RUN curl -fsSL -o /tmp/terraform.zip \
"https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" \
&& unzip /tmp/terraform.zip -d /usr/local/bin \
&& rm -f /tmp/terraform.zip \
&& terraform -version

ENTRYPOINT ["/bin/bash", "-lc"]
