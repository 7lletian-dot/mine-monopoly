# Local Runbook

## Services And Ports

| Service | Path | Port | Notes |
| --- | --- | ---: | --- |
| Web client | `monopoly-client` | 80 | Phone and desktop entry point |
| Admin | `monopoly-admin` | 81 | Content editing UI |
| Login | `fatpaper-login` | 82 | Auth UI |
| User server | `fatpaper-user-server` | 83 | Has `/health` |
| Monopoly server | `monopoly-server` | 84 | Room and game APIs, has `/health` |
| MySQL | Docker container `mysql` | 3306 | Root password used during setup: `root` |

## Startup

Use Docker Desktop with WSL 2 enabled. If Docker is slow or stuck, first confirm Docker Desktop says the engine is running, then check:

```powershell
wsl -l -v
docker ps
```

Import the demo DB when starting from a clean MySQL container:

```powershell
docker cp .\monopoly.sql mysql:/tmp/monopoly.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/monopoly.sql"
```

Start the dev stack:

```powershell
.\quick-dev-start.bat
```

Health checks:

```powershell
Invoke-WebRequest -UseBasicParsing http://127.0.0.1:83/health
Invoke-WebRequest -UseBasicParsing http://127.0.0.1:84/health
```

## LAN Mobile Play

Find the desktop LAN IP:

```powershell
ipconfig
```

Open the client on desktop and phone with the same LAN host, for example:

```text
http://192.168.0.104:80
```

Do not change config back to localhost-only. `global.config.ts` should derive API/WebSocket/PeerJS/static hosts from `location.hostname`, otherwise the phone tries to call itself.

## Common Debug Signals

- Phone page opens but APIs fail: inspect `global.config.ts` and browser network hostnames.
- Room joins once but old room ID fails after exit: inspect host cleanup in the room/PeerJS flow.
- Docker installed but commands hang: Docker Desktop engine or WSL distro is not fully ready.
- SQL import succeeds but content missing: confirm the database name is `monopoly` and the container name is `mysql`.

## Docker-Unavailable Fallback

If `docker ps` cannot connect to the Docker Desktop Linux engine, do not treat database import or live room smoke as completed.

Useful fallback checks:

```powershell
node tools/validate-content-expansion.mjs
corepack yarn --cwd monopoly-client build
corepack yarn --cwd monopoly-server tsc --noEmit
```

Report the result as static validation/build coverage, and explicitly say that SQL import plus browser room testing still need Docker/MySQL.
