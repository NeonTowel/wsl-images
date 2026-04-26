# wsl-images

Preconfigured Fedora 43 WSL image built with Podman. Ships a `developer` user
with systemd, zsh, and a curated set of languages, CLIs, and dev tools —
ready to import into WSL with `wsl --import`.

## What's included

**Languages**: Go, Rust (+ rust-analyzer), Node.js (via fnm)

**CLIs**: kubectl, kind, tilt, dagger, az, azd, gcloud, oc

**Tools**: starship, fzf, bat, lsd, direnv, difft, gum, glow, gomplate, 7zip

**Apps**: claude, codex, gemini, opencode, mods, crush

**Base**: git, gcc, curl, wget, vim, zsh, podman, python3-pip, socat

All tooling is installed via [oh-my-taskfiles](https://github.com/NeonTowel/oh-my-taskfiles).

## Build

Requires [go-task](https://taskfile.dev) and Podman.

```bash
task build    # → dist/fedora43-wsl.tar.gz + dist/checksums.txt
```

## Release

Releases are manual — no CI. Once builds are stable, `semantic-release` will
generate changelogs and GitHub releases from conventional commits (see
`.releaserc.json`).

## Import into WSL

```powershell
wsl --import Fedora43 C:\wsl\Fedora43 .\dist\fedora43-wsl.tar.gz
wsl -d Fedora43
```

## License

[Unlicense](LICENSE) — public domain.
