# Docker stack module

Creates a bridge network, a named data volume, an application container and a reverse proxy. Only the proxy is published, on localhost. The application image must expose an internal HTTP port, provide the tools required by the configurable `healthcheck_test` command, and write durable data to `data_path`. Its proxy image must listen on port 8080 and forward to `api:<your-port>`. Build both images before applying, or reference registry images that satisfy this contract.

Pass a unique name, host port, API and proxy image tags, health-check command, data mount path and optional non-secret `api_env` values. The example in `examples/local` sets every input.

This is a single-engine lab, not a high-availability deployment. Docker daemon access is privileged; use a dedicated local engine and do not expose its socket. Rebuild under a unique tag when changing an image.
