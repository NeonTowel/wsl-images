<!-- This file provides guidance to AI coding agents like Claude Code (claude.ai/code), Cursor AI, Codex, Gemini CLI, GitHub Copilot, and other AI coding assistants when working with code in this repository. -->

# AGENTS.md — Fedora WSL Image Build Repository

This repository builds a customized Fedora 43 WSL container image using Podman
on WSL. All builds route through a local Squid caching proxy via volume-mounted
CA trust — no proxy configuration or CA certs are ever baked into built images.

---

## Commands

```bash
task build              # build all WSL images → dist/*.tar.gz + checksums
task list               # list available task targets
task release            # runs build release (release automation using CI is WIP)
```

**Always use go-task.** Direct `podman build` will miss the CA trust volume
mount and produce SSL errors. There are no lint or test commands — this is a
build-only repository.

---

## Architecture

### Build Pipeline

```
taskfile.yaml          → orchestrator: defines IMAGES list, calls lib/build.yaml
lib/build.yaml         → internal task: podman build + save + gzip + sha256sum
Fedora43.Containerfile → image definition: two-phase build (root → user → root)
context/               → build context (only dir sent to Podman via .containerignore)
dist/                  → output: .tar.gz archives + .sha256 checksums
```

`taskfile.yaml` defines an `IMAGES` array. Each entry specifies a Containerfile,
context dir, tag (with git short hash), and output archive path. The `build`
task iterates over this array calling `build:image` from `lib/build.yaml`.

`lib/build.yaml` does three things per image:
1. `podman build` with `--volume /etc/pki/ca-trust:/etc/pki/ca-trust:ro` and
   `--squash-all` — plus a `DRA_GITHUB_TOKEN` build-arg extracted from
   `~/.config/gh/hosts.yml` if present
2. `podman save` to a tar archive
3. Optional gzip + sha256sum with a cumulative `dist/checksums.txt`

### Containerfile Structure (Fedora43)

The Containerfile has two build phases:

**Phase 1 — Root** (system packages + base scripts):
- `dnf install` core packages (git, gcc, curl, zsh, etc.)
- `context/scripts/base/cli.sh` — installs kind, tilt, dagger CLIs
- `context/scripts/base/components.sh` — installs podman, python3-pip
- `context/scripts/base/user.sh` — creates `developer` user, configures
  wsl.conf (systemd, default user, automount, interop)

**Phase 2 — User** (`developer`), via Oh-My-Taskfiles (omt):
- `omt.sh` — installs oh-my-taskfiles framework, omt binary, zsh setup
- `omt-languages.sh` — Go, Rust (+ rust-analyzer), Node.js (via fnm)
- `omt-tools.sh` — 7zip, gum, glow, gomplate, fonts, fzf, lsd, bat,
  starship, az, azd, gcloud, awesome-git, direnv, openshift, k8s, difft
- `omt-apps.sh` — claude, codex, gemini, opencode, mods, crush

Final root cleanup removes caches, docs, locales, pyc files.

### Script Conventions

All scripts in `context/scripts/` follow these patterns:
- `set -e` at the top (fail-fast)
- `omt/` scripts guard with `whoami != $USER_NAME` check — they must run as
  the non-root user
- `base/` scripts run as root
- Helper functions (`install_binary`, `install_binary_from_archive`) live in
  `cli.sh` — reuse them for new CLI tool installations
- Scripts use `$USER_NAME` and `$WORKDIR` env vars set via Containerfile ARGs

### Release (WIP)

Release is manual by design — no CI pipeline. The `task release` target calls
`build`, and `.releaserc.json` configures `semantic-release` to generate
changelogs and publish GitHub releases with the `.tar.gz` + `.sha256` assets.
This will be wired up once builds are stable.

---

## Caching Proxy Infrastructure

A Squid 6.x forward proxy with SSL bump handles all HTTPS traffic during builds.
It terminates TLS using a local CA, caches RPMs/tarballs/binaries to
`/var/spool/squid` (50 GB disk cache).

### How it works

- Proxy env vars (`HTTP_PROXY`, `HTTPS_PROXY`) are set in
  `~/.config/containers/containers.conf` — inherited transparently by all
  `podman build` and `podman run` invocations
- The Squid CA cert is **volume-mounted at build time only** via `lib/build.yaml`
  — never baked into images
- Proxy endpoint: `http://host.containers.internal:3128`

### Containerfile Rules

**Never add proxy or CA artifacts to Containerfiles:**

```Containerfile
# ❌ NEVER do this
COPY squid-ca.crt /etc/pki/ca-trust/source/anchors/
RUN update-ca-trust
ARG HTTP_PROXY
```

The correct Containerfile pattern for package installation:

```Containerfile
RUN dnf update -y && \
    dnf install -y --nodocs --setopt=install_weak_deps=False \
      <packages> && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /tmp/* /var/tmp/*
```

### Cache Monitoring

```bash
squidclient -h 127.0.0.1 -p 3128 mgr:info       # hit rate + storage stats
squidclient -h 127.0.0.1 -p 3128 mgr:storedir    # disk utilization
sudo tail -f /var/log/squid/access.log | awk '{print $4, $5, $7}'  # live log
```

Key access log codes: `TCP_HIT` (cached), `TCP_MISS` (fetched + stored),
`TCP_TUNNEL` (SSL bump not firing — check config).

### Squid Config Reference

- `http_port 3128 ssl-bump` — SSL bump on http_port, NOT https_port
- `cache_dir aufs /var/spool/squid 51200 64 256` — 50 GB aufs disk cache
- `cache_mem 0 MB` — disk-only, minimal RAM
- Binary assets (rpm, tar.gz, xz, zip): 6h TTL
- Package metadata (xml, json, repomd): 1h TTL
- `visible_hostname 127.0.0.1` — required for squidclient in Squid 6

---

## Key Conventions

- **Commits**: conventional commits (`feat`, `fix`, `perf`, `deps`, `docs`, `chore`)
- **Build context**: only `context/` is sent to Podman (see `.containerignore`)
- **Image squashing**: `--squash-all` flattens all layers into one
- **No weak deps**: always use `--setopt=install_weak_deps=False` with dnf
- **No docs in image**: always use `--nodocs` with dnf install
- **Cleanup**: every RUN that installs packages must clean caches in the same layer
