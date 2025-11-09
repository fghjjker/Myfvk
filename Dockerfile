# Utiliser Ubuntu 22.04 comme base
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Mise à jour + installation des paquets nécessaires
RUN apt-get update && \
    apt-get install -y \
        sudo \
        curl \
        unzip \
        wget \
        xvfb \
        x11vnc \
        openbox \
        firefox \
        tigervnc-standalone-server \
        qemu-system-x86 \
        net-tools \
        git \
        locales && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Configurer la locale
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Installer Node.js 14.x (nécessaire pour code-server)
RUN curl -fsSL https://deb.nodesource.com/setup_14.x | bash - && \
    apt-get install -y nodejs

# Installer code-server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Créer un utilisateur non-root avec accès sudo sans mot de passe
RUN useradd -m -s /bin/bash developer && \
    usermod -aG sudo developer && \
    echo "developer ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/developer && \
    chmod 0440 /etc/sudoers.d/developer

# Passer à l'utilisateur developer
USER developer
WORKDIR /home/developer

# Créer un script de démarrage combiné
RUN echo '#!/bin/bash\n\
openbox-session &\n\
vncserver -geometry 1280x800 -depth 24 :1 &\n\
code-server --auth none --bind-addr 0.0.0.0:8080\n' > start.sh && \
    chmod +x start.sh

# Exposer les ports : 8080 pour VSCode et 5901 pour VNC
EXPOSE 8080 5901

# Commande de démarrage
CMD ["bash", "start.sh"]
