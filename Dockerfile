# Recon demo as a Docker app (Ops Console: New app → Docker). The console sets PORT and the app's settings
# (DATABASE_URL, REDIS_URL, …) and runs the image with the server's network, so a database or Valkey on the server is
# at 127.0.0.1 as usual.
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY app ./app
COPY samples ./samples
# not root inside the container; the file folders (inbox, archive, …) in /data/files
RUN useradd --system --uid 10001 recon && mkdir -p /data/files && chown -R recon /data/files
USER recon
ENV FILES_DIR=/data/files
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
