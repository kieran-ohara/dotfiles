# hermes-agent caps requires_python below 3.14.
FROM python:3.13-slim

RUN pip install --no-cache-dir hermes-agent

WORKDIR /workdir

ENTRYPOINT ["hermes"]
