FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git jq vim nano \
    python3 python3-pip python3-venv \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir twine build requests setuptools wheel

# Lab directory layout
RUN mkdir -p /lab/packages /lab/exercises /home/attacker
WORKDIR /home/attacker

# Pre-configure npm — _auth = base64("attacker:attacker123"), Verdaccio accepts Basic auth
RUN echo '//verdaccio:4873/:_auth=YXR0YWNrZXI6YXR0YWNrZXIxMjM=' > /home/attacker/.npmrc && \
    echo 'registry=http://verdaccio:4873' >> /home/attacker/.npmrc

# Pre-configure pip/twine for pypiserver
RUN mkdir -p /home/attacker && printf '[distutils]\nindex-servers = pypiserver\n\n[pypiserver]\nrepository: http://pypiserver:8080\nusername: attacker\npassword: attacker123\n' > /home/attacker/.pypirc

ENV HOME=/home/attacker
CMD ["sleep", "infinity"]
