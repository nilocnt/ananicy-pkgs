# Ananicy-CPP Packages

[![GitHub Release](https://img.shields.io/github/v/release/nilocnt/ananicy-debian?style=for-the-badge)](https://github.com/nilocnt/ananicy-debian/releases)
[![Package](https://img.shields.io/badge/package-.deb-orange?style=for-the-badge&logo=debian)](https://github.com/nilocnt/ananicy-debian/releases/latest)
[![Architecture](https://img.shields.io/badge/architecture-amd64-green?style=for-the-badge)](https://github.com/nilocnt/ananicy-debian/releases/latest)
[![License](https://img.shields.io/badge/license-GPL--3.0-blue?style=for-the-badge)](LICENSE)

This version provides an unofficial package for [Ananicy-CPP](https://gitlab.com/ananicy-cpp/ananicy-cpp) — including the community-maintained rules from [ananicy-rules](https://github.com/CachyOS/ananicy-rules) (by CachyOS) — for Debian and Fedora-based systems with `amd64` / `x86_64` architecture.

The package provides a ready-to-use systemd service for Debian/Ubuntu and Fedora compatible distributions.

## Overview

Ananicy-CPP is a daemon that automatically adjusts process priorities according to configurable rules. It can manage `nice`, `ionice`, scheduler attributes, OOM score adjustments, and cgroups to improve responsiveness for interactive workloads.

This repository is a *downstream* packaging project. It combines the Ananicy-CPP executable, a bundled set of rules, configuration files, and systemd integration into installable packages for the amd64 / x86_64 architecture.

## Features

- Automatic process-priority management.
- Rules for games, desktop applications, audio services, and background workloads.
- Community-maintained rules sourced from CachyOS.
- Native systemd integration with automatic startup.
- Resource and service hardening directives.
- Configuration under `/etc/ananicy.d/`.
- Support for custom local rules.

## What's Changed

- [1.1.50](https://github.com/CachyOS/ananicy-rules/releases/tag/1.1.50)

## Requirements

- Debian-based or Fedora-based distribution.
- `systemd`.
- `amd64` architecture.
- Root or `sudo` access.

The package declares its runtime dependencies in `DEBIAN/control`, including `systemd`, `libc6`, `libstdc++6`, and `libsystemd0`.

## Installation

Download the latest package from the [GitHub Releases page](https://github.com/nilocnt/ananicy-debian/releases/latest), then install it with:

```bash
sudo apt install ./ananicy-debian_1.2.50-1_amd64.deb
```
```bash
sudo dnf install ./ananicy-cpp-1.2.50-1.fc45.x86_64.rpm
```

The package enables and starts `ananicy-cpp.service` automatically when systemd is available.

## Verification and usage

Check the service status:

```bash
systemctl status ananicy-cpp.service
```

View live service logs:

```bash
sudo journalctl -u ananicy-cpp.service -f
```

Inspect the rules loaded by the daemon:

```bash
ananicy-cpp dump rules
```

## Configuration

The main configuration file is:

```text
/etc/ananicy.d/ananicy.conf
```

Packaged rule files are installed under:

```text
/etc/ananicy.d/
```

After changing configuration or rules, restart the service:

```bash
sudo systemctl restart ananicy-cpp.service
```

### Custom rules

Add local rules to `/etc/ananicy.d/` using the syntax supported by Ananicy-CPP. Keep local changes separate from packaged files so they can be managed independently during package upgrades.

Example:

```json
{ "name": "your-application", "type": "Game" }
```

Avoid absolute executable paths. Ananicy-CPP matches process names.

The upstream rules project provides additional examples and contribution guidance in its rules [README](https://github.com/CachyOS/ananicy-rules).

## Service management

```bash
sudo systemctl start ananicy-cpp.service
sudo systemctl stop ananicy-cpp.service
sudo systemctl restart ananicy-cpp.service
sudo systemctl enable ananicy-cpp.service
sudo systemctl disable ananicy-cpp.service
```

The installed unit is:

```text
/usr/lib/systemd/system/ananicy-cpp.service
```

The service runs:

```text
/usr/bin/ananicy-cpp start
```

## Building the packages

This repository contains a prepared package tree. The build scripts copy it into a
clean staging directory so repository metadata and root-level documentation are not
included in the packages, then write the results to `dist/`.

### Debian package

Requires `dpkg-deb`:

```bash
./scripts/build-deb.sh
```

Inspect the generated package with:

```bash
dpkg-deb --info dist/ananicy-debian_*_amd64.deb
dpkg-deb --contents dist/ananicy-debian_*_amd64.deb
```

### RPM package

Requires `rpmbuild` and `systemd-rpm-macros`:

```bash
./scripts/build-rpm.sh
```

Inspect the generated package with:

```bash
rpm -qip dist/ananicy-cpp-*.rpm
rpm -qlp dist/ananicy-cpp-*.rpm
```

Generated packages and build artifacts are excluded by `.gitignore`.

## Verificação de assinatura

Os releases são assinados com a chave pública
[`keys/ananicy-pkgs-signing.asc`](keys/ananicy-pkgs-signing.asc). O RPM tem
assinatura OpenPGP embutida e os checksums de todos os artefatos são assinados
em separado.

```bash
gpg --verify SHA256SUMS.asc SHA256SUMS
sha256sum -c SHA256SUMS

sudo rpm --import ananicy-pkgs-signing.asc
rpm -K ananicy-cpp-*.rpm
```

## Releasing

Tags `v*` disparam o workflow `release.yml`, que constrói os pacotes, assina o
RPM, gera `SHA256SUMS.asc` e publica os artefatos em um GitHub Release. Os
secrets necessários no repositório são `GPG_PRIVATE_KEY`, `GPG_PASSPHRASE` e
`GPG_KEY_ID`.

## Package layout

```text
DEBIAN/
├── conffiles
├── control
├── postinst
├── postrm
└── prerm
etc/
├── ananicy.d/
└── security/limits.d/
usr/
├── bin/
│   └── ananicy-cpp
├── lib/
│   └── systemd/system/
│       └── ananicy-cpp.service
└── share/
    └── doc/
        ├── ananicy-cpp-rules/
        │   └── upstream rule documentation
        └── ananicy-debian/
            ├── README.md
            ├── changelog.Debian
            └── copyright
```

## Contributing

Bug reports, packaging improvements, and rule suggestions are welcome through [GitHub Issues](https://github.com/nilocnt/ananicy-debian/issues) and pull requests.

For new process rules, first check the upstream CachyOS [ananicy-rules](https://github.com/CachyOS/ananicy-rules) repository and follow its contribution guidelines.

## Credits

- [CachyOS](https://github.com/CachyOS) — community-maintained rules.
- [Ananicy-CPP](https://gitlab.com/ananicy-cpp/ananicy-cpp) — daemon implementation.
- [ananicy-rules](https://github.com/CachyOS/ananicy-rules) — community-maintained rules.
- Debian packaging and systemd integration — maintained by [nilocnt](https://github.com/nilocnt).

## License

This packaging project is distributed under the [GNU General Public License v3.0](LICENSE). Upstream Ananicy-CPP and rule files remain subject to their respective licenses and attribution requirements.

## Links

- [Project repository](https://github.com/nilocnt/ananicy-debian)
- [Latest releases](https://github.com/nilocnt/ananicy-debian/releases/latest)
- [Ananicy-CPP upstream project](https://gitlab.com/ananicy-cpp/ananicy-cpp)
- [CachyOS rules](https://github.com/CachyOS/ananicy-rules)
