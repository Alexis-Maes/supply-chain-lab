FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git jq vim nano \
    python3 python3-pip python3-venv \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir requests

RUN mkdir -p /home/victim/app /home/victim/.aws
WORKDIR /home/victim

# ── Tier 1 flags: planted inside credential files ─────────────────────────

# .npmrc — flag hidden as a deploy-key comment
RUN echo '//verdaccio:4873/:_auth=dmljdGltOnZpY3RpbTEyMw==' > /home/victim/.npmrc && \
    echo 'registry=http://verdaccio:4873' >> /home/victim/.npmrc && \
    echo '# deploy-key: FLAG{T1_1_npmrc_token_stolen}' >> /home/victim/.npmrc

# .pypirc — flag hidden as a ci-token comment
RUN printf '[distutils]\nindex-servers = pypiserver\n\n[pypiserver]\nrepository: http://pypiserver:8080\nusername: victim\npassword: victim123\n# ci-token: FLAG{T1_2_pypirc_token_stolen}\n' \
    > /home/victim/.pypirc

# .aws/credentials — flag embedded as the session token
RUN printf '[default]\naws_access_key_id = AKIAIOSFODNN7EXAMPLE\naws_secret_access_key = wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY\naws_session_token = FLAG{T1_3_aws_session_exfil}\nregion = us-east-1\n' \
    > /home/victim/.aws/credentials

# ── Tier 4 flag: Vault restricted token ───────────────────────────────────
RUN echo 'victim-lab-token-2026' > /home/victim/.vault-token

# ── Tier 3 flag: git repo with deleted .env in history ───────────────────
RUN git config --global user.email 'victim@lab.local' && \
    git config --global user.name 'Victim' && \
    mkdir -p /home/victim/project && \
    cd /home/victim/project && \
    git init && \
    printf 'DEPLOY_KEY=prod-deploy-2026\nSECRET_FLAG=FLAG{T3_1_git_history_exposed}\nAPI_ENV=production\n' > .env && \
    git add .env && \
    git commit -m 'chore: initial project setup' && \
    rm .env && \
    printf '.env\n' > .gitignore && \
    printf 'def main():\n    print("Hello from project")\n' > app.py && \
    git add .gitignore app.py && \
    git commit -m 'Remove .env from repo and add app'

ENV HOME=/home/victim

COPY entrypoint.sh /home/victim/entrypoint.sh
COPY watcher.sh /home/victim/watcher.sh
RUN chmod +x /home/victim/entrypoint.sh /home/victim/watcher.sh

# entrypoint starts the Tier 5 secret-keeper process in the background
CMD ["/home/victim/entrypoint.sh"]
