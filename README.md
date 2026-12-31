# TokenXfer Releases

Official distribution repository for **TokenXfer** pre-built desktop binaries and release checksums.

- **Website**: https://tokenxfer.ai
- **Source code**: TokenXfer is proprietary (closed-source) software. This repository contains only official release binaries, checksums (`SHA256SUMS.txt`), installation scripts, and public issue tracking — no source code is published here.

## Quick Install (macOS · Apple Silicon)

```bash
curl -fsSL https://raw.githubusercontent.com/tokenxfer/releases/main/install.sh | sh -s -- --open
```

Or once `tokenxfer.ai/install.sh` is published:

```bash
curl -fsSL https://tokenxfer.ai/install.sh | sh -s -- --open
```

The installer downloads the official release archive from [GitHub Releases](https://github.com/tokenxfer/releases/releases), verifies its SHA-256 checksum against `SHA256SUMS.txt`, and atomically installs `TokenXfer.app` into `/Applications`.

## Security & Verification

- Every release archive is accompanied by `SHA256SUMS.txt`.
- Built-in in-app updates verify both Ed25519 release signatures and per-piece + full-file SHA-256 digests before applying.

## License

Copyright © TokenXfer. All Rights Reserved. See [LICENSE](./LICENSE).
