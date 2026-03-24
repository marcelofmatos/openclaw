FROM ghcr.io/openclaw/openclaw:latest

ENV START_SCHEDULER=1  START_GATEWAY=1 

USER root

# Atualizar repositórios e instalar ferramentas essenciais
RUN apt update \
    && apt install -y \
       apt-transport-https ca-certificates curl gnupg lsb-release \
       # Básicas (já existentes)
       sudo \
       vim \
       jq \
       # Ferramentas de rede e debug
       curl \
       wget \
       netcat-openbsd \
       dnsutils \
       iputils-ping \
       # Áudio e voz (para interação por microfone)
       sox \
       ffmpeg \
       # Python e pip (útil para várias integrações)
       python3 \
       python3-pip \
       python3-dotenv \
       # Ferramentas de desenvolvimento
       git \
       build-essential \
       # Utilitários do sistema
       htop \
       tree \
       ncdu \
       # Processamento de texto
       ripgrep \
       # Manipulação de imagens
       imagemagick \
       # Cliente PostgreSQL (útil para projetos)
       postgresql-client \
       # Redis CLI
       redis-tools \
       supervisor \
       cron \
    && apt clean \
    && rm -rf /var/lib/apt/lists/*
    
    
# docker

# Criar o diretório de chaves, se não existir
RUN mkdir -p /etc/apt/keyrings

# Baixar e adicionar a chave GPG do Docker
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Adicionar o repositório Docker às fontes do APT
RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

RUN apt update \
    && apt install -y docker-ce-cli \
    && apt clean \
    && rm -rf /var/lib/apt/lists/*
    
# grupo docker
RUN groupadd -g 141 docker && adduser node docker

# Instalar ferramentas Python úteis
# RUN pip3 install --no-cache-dir --break-system-packages \
#     # Para transcrição de áudio local (opcional)
#     # openai-whisper \
#     # Utilitários
#     httpie \
#     yt-dlp

# Configurar sudo para o usuário node sem senha (desenvolvimento)
#RUN echo "node ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
# o sudo e outras opções estão configuradas no ./etc
COPY etc etc/

# Criar diretórios úteis
RUN mkdir -p /home/node/audio /home/node/temp \
    && chown -R node:node /home/node/audio /home/node/temp

USER node

# Configurar aliases úteis
RUN echo 'alias ll="ls -la"' >> ~/.bashrc \
    && echo 'alias openclaw-logs="openclaw logs --follow"' >> ~/.bashrc \
    && echo 'alias status="openclaw status"' >> ~/.bashrc \
    && echo 'alias doctor="openclaw doctor"' >> ~/.bashrc

# Definir diretório de trabalho
#WORKDIR /home/node/.openclaw/workspace
