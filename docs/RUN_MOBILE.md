# Mobile Run Guide

## Goal

Run FatPaper Monopoly on a computer and join from phones on the same WiFi.

## Verified Environment

- Windows: Windows 10 Home 10.0.19045 x64
- Node: `v24.15.0`
- Yarn: `1.22.22` via `corepack yarn`
- MySQL route: Docker Desktop + `mysql:8.3.0`
- Computer LAN IP: `192.168.0.104`

## Services

- Client: `http://192.168.0.104:80`
- Login: `http://192.168.0.104:81`
- Admin: `http://192.168.0.104:82`
- User server: `http://192.168.0.104:83`
- Monopoly server: `http://192.168.0.104:84`
- PeerJS server: `192.168.0.104:85`
- MySQL: `localhost:3306`

## First-Time Setup

```powershell
corepack yarn -v

$projects = @(
  "fatpaper-login",
  "fatpaper-user-server",
  "monopoly-admin",
  "monopoly-client",
  "monopoly-server"
)

foreach ($project in $projects) {
  Push-Location $project
  corepack yarn install --frozen-lockfile
  Pop-Location
}
```

## Database With Docker Desktop

```powershell
docker pull mysql:8.3.0
docker compose -f docker-compose-local.yml up -d mysql
docker exec -i mysql mysql -uroot -proot -e "CREATE DATABASE IF NOT EXISTS monopoly; CREATE DATABASE IF NOT EXISTS fatpaper_user;"
docker cp .\monopoly.sql mysql:/tmp/monopoly.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/monopoly.sql"
docker exec -i mysql mysql -uroot -proot -e "SELECT COUNT(*) AS maps FROM monopoly.map; SELECT COUNT(*) AS roles FROM monopoly.role; SELECT COUNT(*) AS cards FROM monopoly.chance_card;"
```

Expected result on this machine:

- `maps = 2`
- `roles = 2`
- `cards = 18`

## Start Services

Foreground start:

```powershell
cd E:\33\dfw\mine-monopoly\fatpaper-user-server
corepack yarn dev
```

Open separate terminals for the rest:

```powershell
cd E:\33\dfw\mine-monopoly\monopoly-server
corepack yarn dev
```

```powershell
cd E:\33\dfw\mine-monopoly\fatpaper-login
corepack yarn dev
```

```powershell
cd E:\33\dfw\mine-monopoly\monopoly-client
corepack yarn dev
```

```powershell
cd E:\33\dfw\mine-monopoly\monopoly-admin
corepack yarn dev
```

Background start that worked in this session:

```powershell
Start-Process -FilePath "C:\Program Files\nodejs\corepack.cmd" -ArgumentList "yarn","dev" -WorkingDirectory "E:\33\dfw\mine-monopoly\monopoly-server" -WindowStyle Hidden
Start-Process -FilePath "C:\Program Files\nodejs\corepack.cmd" -ArgumentList "yarn","dev" -WorkingDirectory "E:\33\dfw\mine-monopoly\fatpaper-login" -WindowStyle Hidden
Start-Process -FilePath "C:\Program Files\nodejs\corepack.cmd" -ArgumentList "yarn","dev" -WorkingDirectory "E:\33\dfw\mine-monopoly\monopoly-client" -WindowStyle Hidden
Start-Process -FilePath "C:\Program Files\nodejs\corepack.cmd" -ArgumentList "yarn","dev" -WorkingDirectory "E:\33\dfw\mine-monopoly\monopoly-admin" -WindowStyle Hidden
```

## Health And URL Checks

```powershell
Invoke-WebRequest http://127.0.0.1:83/health -UseBasicParsing
Invoke-WebRequest http://192.168.0.104:83/health -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:84/health -UseBasicParsing
Invoke-WebRequest http://192.168.0.104:84/health -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:80/index.html -Headers @{ Accept = "text/html" } -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:81/index.html -Headers @{ Accept = "text/html" } -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:82/index.html -Headers @{ Accept = "text/html" } -UseBasicParsing
```

Notes:

- `Invoke-WebRequest` to `/` may return `404` for Vite dev servers; `/index.html` with `Accept: text/html` works reliably.

## Phone Test

Open `http://192.168.0.104:80` on the phone.

Use the computer as the room creator for the first test. The original P2P version is most stable when the desktop browser acts as host.

## Import Content Expansion Pack

After MySQL is running and the base `monopoly.sql` data has been imported, run:

```powershell
docker cp .\docs\content\sql\2026-04-29-content-expansion.sql mysql:/tmp/content-expansion.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/content-expansion.sql"
```

After importing, create a room and confirm that `皮皮`, `33`, `77`, and `甜甜矿镇` are visible. The new roles are presentation-only in this pack and do not add passive skills or change existing gameplay rules.

## Mobile Test Result

- Desktop URL: `http://127.0.0.1:80/index.html`
- Phone URL: `http://192.168.0.104:80`
- Room flow: pending manual device verification
- First game loop: pending manual device verification

## Known Blockers

- Issue: `corepack enable` could not write shims into `C:\Program Files\nodejs`.
- Fix: use `corepack yarn ...` directly instead of relying on `yarn.cmd`.

- Issue: piping `Get-Content .\monopoly.sql -Raw | docker exec ... mysql` corrupted SQL content on this machine.
- Fix: copy the SQL file into the container first, then import it from inside the container.

- Issue: git commits are blocked because Git user identity is not configured on this machine.
- Fix: configure `git config --global user.name "..."` and `git config --global user.email "..."` before committing.
