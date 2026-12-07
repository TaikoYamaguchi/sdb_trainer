# U7 service configuration and local rehearsal

## Runtime inputs

The source uses Compose plugin 5.8.1, Nginx 1.30.8 and pgAdmin 9.19. The U0 freeze records the multi-platform indexes and Linux AMD64/ARM64 manifests. The isolated runner verifies the frozen Compose release binary. A previously downloaded exact binary may be supplied through SUPERO_COMPOSE_PLUGIN. The runner uses only the reviewed Colima socket and a unique internal network.

| Input | Meaning |
| --- | --- |
| SUPERO_PG19_VOLUME, SUPERO_PG_ADMISSION_VOLUME | U6's distinct admitted PostgreSQL storage and read-only verification volume. Use the U6 recovery procedure to prepare them. |
| POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD, DATABASE_URL | The existing authorized database name, application login, its private password and the corresponding SQLAlchemy DSN. The SQL readiness query uses TCP to the postgres service. The isolated fixture supplies its own exact guarded alias. |
| SUPERO_IMAGES_VOLUME, SUPERO_VIDEOS_VOLUME | Distinct external volumes mounted at /app/app/images and /app/app/videos inside the backend, including under the dev source bind. |
| SUPERO_PGADMIN_VOLUME | Existing compatible pgAdmin store at /var/lib/pgadmin. The checked-in startup command admits an initialized store with an active internal administrator. It never bootstraps a replacement login. |
| SUPERO_NGINX_TLS, SUPERO_TLS_DIR | Default off preserves the existing HTTP listener. To enable TLS on the established HTTPS mapping, select on and supply a directory containing fullchain.pem and privkey.pem. |

Keep live inputs in private runtime configuration. The configuration printed by Compose may contain credentials. Use config --quiet for operational syntax checks. pgAdmin accepts local connections on dev port 18088 and prod port 8088. Use an already authorized local administration path. Its saved login and PostgreSQL login have separate roles.

## Preparing and retaining stores

For a future authorized cutover, identify the actual prior server image IDs, mounted volumes, writable layer and complete configuration, including the previous pgAdmin version. Fence writes before copying. Stop the incumbent pgAdmin instance cleanly and preserve the entire mount, including any SQLite sidecars, permissions and its storage directory. Copy into a different volume compatible with the candidate. Preserve the old version and its untouched copy. For a deliberately new installation, use the pinned vendor image offline on a verified empty volume with the intended private PGADMIN_DEFAULT_EMAIL and PGADMIN_DEFAULT_PASSWORD_FILE. Confirm the account before admitting the store.

Copy all user image and video files from the actual old backend paths, including files in its writable layer or dev bind. Reconcile a relative-path/size/SHA256 inventory before and after copying, then verify every database media path maps to the intended bytes. Verify permissions using the actual service UID. Retain the incumbent files and data-volume identities. Missing sources, missing referenced bytes, unknown target identity or mismatched inventories block cutover.

After verification, provision a regular .supero-store file at the root of each candidate volume. Its single line is images:VOLUME_NAME, videos:VOLUME_NAME or pgadmin:VOLUME_NAME using the actual external volume name. These labels detect accidental cross-wiring. They are created by the operator after validating the copy, never by ordinary service startup. The actual DB recovery receipt and its independent admission record still follow U6. Restarting the worker retains U5's scanner and watchdog behavior.

For backout, stop writers, restore the prior configuration and image IDs, and return to the preserved compatible admin store. Account for candidate-only users, registrations and media writes before reopening the old service. Preserve all U5 broker persistence. Follow the U6 forward/rollback procedure for database major differences. Operational G5 is tracked in issue #14.

## Reproduction

Run inside the worktree on the local ARM64 Colima test environment. Each invocation stages allowlisted source with synthetic authentication material and creates fresh resource identities. Local receipts live under .u0-runtime/u7-*.

```sh
python3 scripts/u6_rehearsal.py negative
scripts/test_backend.sh -q
python3 scripts/u7_stack.py dev
python3 scripts/u7_stack.py prod
```

The dev and prod runs render their actual overlay with an empty env file, then start their six services on the generated internal-only network. The scripts/test.sh alias forwards its pytest arguments to the isolated backend suite. The application-facing tests use generated accounts and media. If an ownership check stops cleanup, retain the local model and compare each project label, volume identity, container ID and network member before removing any owned resources.

Ordinary Compose restarts give PostgreSQL 75 seconds before Docker escalates its stop signal. The PostgreSQL entrypoint closes a project-local HTTP admission marker, waits for admitted API transactions to finish and forwards fast shutdown. The backend reads the same local volume read-only. Keep that coordination volume attached to the same project during restarts. It contains the project identity and readiness state only. New arrivals wait up to 50 seconds for authenticated readiness before receiving HTTP 503. Power loss, forced shutdowns and long-running external SQL are outside the local qualification.
