# 9Router state

9Router creates these under `%APPDATA%\9router` on the host:

```text
jwt-secret
auth\cli-secret
db\data.sqlite
db\data.sqlite-shm
db\data.sqlite-wal
mitm\rootCA.key
mitm\rootCA.crt
model-catalog.json
runtime\
```

`jwt-secret`, `auth\cli-secret`, `db\data.sqlite`, and `mitm\rootCA.key` are secrets. `runtime\node_modules` is large and reinstallable. `model-catalog.json` can be regenerated.

None of these are included in this template.

The portable 9Router needs `127.0.0.1:20128`. If an installed 9Router already owns that port, the portable copy will not start.
