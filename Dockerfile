# syntax=docker/dockerfile:1
# Using latest python image - definitely don't use in prod but for this purpose it's fine
FROM python:latest

# Stops docker writing pyc files to disk, then forces docker to sent logs to stdout/err, good for real-time logging
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Setting working directory
WORKDIR /app

# Dependencies
# Updates packages, installs essential compilers & libraries, clears cached package lists to keep image size low
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Project Files
# Copies my toml and readme into the container, dependency management & packaging
COPY pyproject.toml README.md /app/
COPY app /app/app

# Install pip deps
# Installs the project based on the pyproject.toml, then clears pip cache for image size again
RUN pip install --upgrade pip \
    && pip install . \
    && pip cache purge

# Tells docker to expose port 8000, but doesn't publish that, need -p 8000:8000 when running
EXPOSE 8000

# Checks our healthcheck endpoint, retries every 30s
HEALTHCHECK --interval=30s --timeout=2s --retries=5 CMD curl -fsS http://localhost:8000/healthz || exit 1

# Runs uvicorn to kickstart the app
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]