# openjk-server

Docker image for a Star Wars Jedi Knight: Jedi Academy multiplayer server: [OpenJK](https://github.com/JACoders/OpenJK) (`openjkded` + the multiplayer game module), built from source. Retail 1.01 and OpenJK clients can join.

**No game data is included.** Mount your Jedi Academy `GameData/base` folder (with `assets0.pk3`…`assets3.pk3`) read-only at `/gamedata/base`. The pk3s are linked into a temporary base path at start, so the container works with a read-only root filesystem plus an exec-enabled `/tmp` tmpfs (`--tmpfs /tmp:exec`; the server binary runs from there).

- Runs as an unprivileged user and needs no capabilities.
- `/ja` is the home path (configs, logs). `base/server.cfg` is created only if missing; it sets voting on and an FFA map rotation.
- GitHub Actions builds `ghcr.io/danpowell88/openjk-server:latest` on every push and weekly.

## Run

```sh
docker run -d --name ja -p 29070:29070/udp \
  -v /path/to/JediAcademy/GameData/base:/gamedata/base:ro -v /path/to/ja-data:/ja \
  --read-only --tmpfs /tmp:exec --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My JA server" ghcr.io/danpowell88/openjk-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `29070` | UDP port |
| `HOSTNAME` | `Jedi Academy` | Server name |
| `GAMETYPE` | `0` | 0 FFA, 3 duel, 4 power duel, 6 team FFA, 7 siege, 8 CTF |
| `START_MAP` | `mp/ffa3` | First map |
| `MAXCLIENTS` | `16` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |
