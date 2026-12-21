# First stage
FROM python:3.11-slim AS builder
WORKDIR /app

# Install asreview, its server dependencies and psycopg2 from PyPI.
# psycopg2 is compiled here, so the final image needs no compiler.
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential libpq-dev \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir --upgrade pip \
    && pip3 install --user --no-cache-dir \
        "asreview>=3,<4" \
        gunicorn \
        psycopg2

# Second stage
FROM python:3.11-slim

VOLUME /project_folder

WORKDIR /app

# psycopg2 needs the libpq runtime library
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /root/.local /root/.local

ENV ASREVIEW_LAB_HOST=0.0.0.0
ENV PATH=/root/.local/bin:$PATH
ENV ASREVIEW_PATH=/project_folder
EXPOSE 5006

ENTRYPOINT ["asreview"]
