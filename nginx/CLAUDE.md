# Nginx

The base Compose service proxies /api to backend:8888. Docker DNS refreshes the upstream address after backend replacement. The whole request body limit is 50 MiB, including multipart framing. Connect, send and read timeouts are 60 seconds. Nginx sets the forwarded scheme and client address from its own connection. Deployments with a separate trusted ingress must verify their proxy topology before selecting this configuration.

HTTP uses the existing dev 28000 or prod 8000 mapping. The optional TLS listener uses dev 28443 or prod 443. Set SUPERO_NGINX_TLS=on and supply a read-only SUPERO_TLS_DIR containing the matching fullchain.pem and privkey.pem. Nginx checks its configuration before it starts. HTTP remains available in TLS mode. The service exposes no pgAdmin route.

The nginx-logs volume retains access.log and error.log. The U8 Logstash reader tails access-u8.log, which adds a generated per-request ID for replay. The access record includes the method, path, protocol and status. Query strings, referrers and authorization fields are intentionally omitted. The application also omits raw Uvicorn access logs. See the U7 runbook for fixture qualification and storage requirements.
