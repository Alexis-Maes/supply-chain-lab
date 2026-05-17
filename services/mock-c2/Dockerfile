FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && mkdir -p /app/loot

COPY server.py .

EXPOSE 8888
CMD ["python", "-u", "server.py"]
