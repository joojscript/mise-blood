# mise-blood

A [mise](https://mise.jdx.dev/) plugin for installing and managing the [Blood programming language](https://github.com/anomalyco/blood).

Blood is an early pre-alpha, general-purpose programming language that compiles to native code and WebAssembly.

## Install

Add this plugin, then install Blood:

```sh
mise plugin install blood https://github.com/joojscript/mise-blood.git
mise use -g blood@latest
```

For a project-specific version:

```sh
mise use blood@0.0.24
```

Verify the active compiler:

```sh
blood --version
```

## Update

Update the plugin and upgrade a `blood@latest` configuration:

```sh
mise plugin update blood
mise upgrade blood
```

An exact version remains pinned. To advance one to the newest release and update the configuration, use:

```sh
mise upgrade blood@latest --bump
```

To switch to a particular version instead:

```sh
mise use -g blood@0.0.24
```

## Uninstall

Remove a specific compiler version:

```sh
mise uninstall blood@0.0.24
```

Remove the plugin and all Blood versions, downloads, and plugin cache managed by mise:

```sh
mise plugin uninstall --purge blood
```

Without `--purge`, mise removes the plugin but keeps installed Blood versions.

## Supported platforms

The plugin installs official archives published by Blood:

| Operating system | Architecture | Upstream status |
|---|---|---|
| macOS 15+ | arm64 (Apple Silicon) | Supported |
| Linux (glibc 2.27+) | x86_64 | Supported |
| Linux (glibc 2.27+) | arm64 | Supported |
| Windows 10/11 | x86_64 | Experimental |

Blood has additional platform requirements. macOS needs Xcode Command Line Tools. Linux needs Clang 16+ and a sufficiently recent CPU. See [Blood's documentation](https://github.com/anomalyco/blood#user-content-get-started) for details.

## Integrity and version behavior

- Versions come from published GitHub releases in `anomalyco/blood`.
- The plugin selects the official archive for the target operating system and architecture.
- Every archive is verified with its release SHA-256 digest. Older GitHub API responses fall back to the release's `SHA256SUMS.txt`.
- The complete archive is retained, including `std-store`, license files, upgrade material, and the optional `blood-dev` executable.
- `BLOOD_TOOLCHAIN=local` is set while the mise-managed version is active. This prevents Blood's built-in `~/.blood` dispatcher from silently replacing the version selected by mise. Project version selection should be managed through mise.

## Usage

Create and run a project:

```sh
blood new hello
cd hello
blood test
blood run
```

Blood's own package and build caches remain in their normal user-level locations; removing a mise installation does not delete those caches.

## Development

Link this checkout as the local plugin:

```sh
mise plugin link --force blood .
```

Run formatting, linting, and the end-to-end install/execute/uninstall test. The test uses temporary mise data, cache, state, and configuration directories, so it does not alter your existing Blood installations:

```sh
mise run format
mise run lint
mise run test
# or everything:
mise run ci
```

The end-to-end test defaults to Blood `0.0.23`. Override it with:

```sh
BLOOD_TEST_VERSION=0.0.24 mise run test
```

## License

This plugin is available under the [MIT License](LICENSE). Blood itself is also MIT licensed.
