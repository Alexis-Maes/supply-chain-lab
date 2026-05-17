FROM python:3.11-slim

# pin bcrypt<4 — bcrypt 4.0+ removed __about__ which passlib 1.7.4 requires
RUN pip install --no-cache-dir pypiserver==2.3.2 "passlib==1.7.4" "bcrypt==3.2.2" && \
    mkdir -p /packages

EXPOSE 8080
CMD ["pypi-server", "run", "-a", ".", "-P", ".", "--host", "0.0.0.0", "--port", "8080", "/packages"]
