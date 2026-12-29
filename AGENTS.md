# Devcontainer

This repository builds the Docker image used as the base for the devcontainer
for the author's personal projects.

The image is Debian slim plus the configuration from the `bootstrap` project
(<https://github.com/kieranpotts/bootstrap>) and a pinned release of `dotiles`
(<https://github.com/kieranpotts/dotfiles>).

The built image is consumed by the devcontainer config in the
`workspace` repository (<https://github.com/kieranpotts/workspace>).

> [!IMPORTANT]
> The capitalized words REQUIRED, MUST, MUST NOT, RECOMMENDED, SHOULD,
> SHOULD NOT, OPTIONAL, and MAY are to be interpreted as described in
> [IETF RFC 2119](https://www.ietf.org/rfc/rfc2119.txt).

## Tech stack

- **Docker**.

- **Make**, wrapping thin **Bash** scripts under `run/`.

- The **pre-commit** framework for commit validation.

## Project structure

- [**`src/Dockerfile`**](./src/Dockerfile)** — The image definition. Installs
  the bootstrap and dotfiles configuration at build time, pinned to specific
  tags via build args. The bootstrap runs as `./run/install --profile=cli`, so
  the image gets only the bootstrap's "core" step set, not the full desktop GUI
  install.

- [**`run/build`**](./run/build)** — Builds the image from `src/Dockerfile`,
  passing in the bootstrap and dotfiles versions as the `BOOTSTRAP_VERSION` and
  `DOTFILES_VERSION` build args.

- [**`run/publish`**](./run/publish)** — Tags and pushes the built image to
  Docker Hub (`kieranpotts/devcontainer`), then logs out.

- [**`CHANGELOG.md`**](./CHANGELOG.md)** — Release history.

## Tools

`make build` and `make publish` need Docker, so run them in a terminal on the
host, rather than in the devcontainer (which doesn't have Docker).

- **`make build`** — Builds the image. Takes the bootstrap and dotfiles
  versions, matching tags in the `bootstrap` and `dotfiles` repositories
  respectively, from the `BOOTSTRAP_VERSION` and `DOTFILES_VERSION` environment
  variables.

- **`make publish`** — Publishes the built image to Docker Hub. Requires
  `DOCKER_USERNAME` and `DOCKER_TOKEN` to be set, and the HEAD commit to be
  tagged with the release version being published.

- **`make version`** — Tag a release point. Interactive. Moves the
  `CHANGELOG.md` "Unreleased" entries under the new version, commits, and
  creates an annotated tag, without pushing.

- **`make format`** — Format the Markdown files, in place. To format only some
  files, run `./run/format <file>...` directly.

## Rules

- MUST pin `BOOTSTRAP_VERSION` and `DOTFILES_VERSION` to real tags in their
  respective upstream repositories when building. The Dockerfile does not
  default to `latest`/`dev`.

- MUST use a `BOOTSTRAP_VERSION` tag that provides `./run/install` and its
  `--profile=cli` flag.

- SHOULD keep the image's tool set defined upstream, in the bootstrap
  repository's `core_step` call sites, rather than maintaining a second tool
  list here. Two lists would drift.

- MUST update `CHANGELOG.md` and tag the HEAD commit with the semantic
  version before running `make publish`, so the published image tag matches
  the Git tag.

- MUST NOT commit a Docker Hub access token. Treat it like a password.
  Regenerate immediately via Docker Hub account settings if one leaks.

- Agents SHOULD use `tmp/` at the repository root as their scratchpad. Create
  the directory as needed. Git ignores its contents.

## References

The following technical standards (TS) govern this project. Fetch and ingest
the relevant standards as-and-when required for the task at hand.

- [**TS-9: Version Control**](https://kieranpotts.com/standards/009/AGENTS.md)
- [**TS-11: Versioning**](https://kieranpotts.com/standards/011/AGENTS.md)
- [**TS-58: Docker**](https://kieranpotts.com/standards/058/AGENTS.md)
- [**TS-60: GitHub Actions**](https://kieranpotts.com/standards/060/AGENTS.md)
