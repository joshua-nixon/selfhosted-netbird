FROM mcr.microsoft.com/devcontainers/base:ubuntu24.04

USER root

#####
##  Setup

RUN apt-get update && apt-get install -y \
  curl \
  tar \
  unzip \
  ca-certificates \
  software-properties-common \
  gnupg

##### 
## Docker

RUN install -m 0755 -d /etc/apt/keyrings \
  && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
  && chmod a+r /etc/apt/keyrings/docker.asc \
  && . /etc/os-release \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" > /etc/apt/sources.list.d/docker.list \
  && apt-get update \
  && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin docker-compose-plugin

#####
## SOPS

RUN curl -LO https://github.com/getsops/sops/releases/download/v3.13.3/sops-v3.13.3.linux.amd64 \
  && chmod +x sops-v3.13.3.linux.amd64 \
  && mv sops-v3.13.3.linux.amd64 /usr/local/bin/sops

#####
##  Cleanup

RUN apt-get clean && rm -rf /var/lib/apt/lists/*