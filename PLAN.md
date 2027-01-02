# Plan: make `claude` available in the devcontainer

TODO: Update bootstrap before doing this. Consolidate
programs that are no longer needed.

## Problem

Opening the workspace devcontainer, `claude` is not found on the `PATH`.

TODO: Consider install all TUIs, not only CLIs, in the devcontainer.

## Findings

- The workspace devcontainer
  (`~/dev/github/personal/.devcontainer/Dockerfile`) is just
  `FROM kieranpotts/devcontainer:latest`. It installs nothing itself.
- The base image is built from this repository. `src/Dockerfile` runs the
  bootstrap's installer with `./run/install --profile=cli`.
- In the bootstrap repository, `run/inc/fn/install-steps.sh:131` declares
  `tui_step "${inc_path}/dev/claude.sh"`. Only the `tui` and `gui` profiles run
  it. The `cli` profile skips it, so the image never gets `claude`.
- The `PATH` in the image already includes `/home/code/.local/bin`, where the
  native installer places `claude`. So `PATH` is not the problem.
- The `anthropic.claude-code` VS Code extension is installed in the container,
  but it is not confirmed to put a `claude` command on the shell's `PATH`.

## Options

### 1. Install in the workspace Dockerfile

Add `RUN curl -fsSL https://claude.ai/install.sh | bash` after `USER code` in
`~/dev/github/personal/.devcontainer/Dockerfile`.

- Pro: single-file change, touches only the workspace image, keeps the base
  image minimal.
- Con: the workspace image installs something the base image doesn't, so the
  two drift. Every rebuild re-runs a `curl | bash`.

### 2. Install in `postStartCommand`

Run the installer from `post-start.sh` on every container start.

- Pro: no image rebuild needed.
- Con: slower starts, needs network every time, and fails offline.

### 3. Change the bootstrap: make `dev/claude.sh` a `cli_step`

Move the step from `tui_step` to `cli_step`, release a new bootstrap tag, bump
`BOOTSTRAP_VERSION` here, and rebuild the base image on the host.

- Pro: the `cli` profile is documented as "the minimal tooling a coding agent
  needs", and Claude Code is arguably core agent tooling. The fix lives in one
  place and applies to every container built from the base image.
- Con: spans two repositories, needs a bootstrap release and a base-image
  rebuild on the host (Docker isn't available in the devcontainer).

### 4. Switch the base image to `--profile=tui`

Installs 41 more steps than `cli` (which has 27). Evaluated below.

## Evaluation of option 4: all TUI programs

### Benefits

- `claude` gets installed, along with other agent CLIs: `opencode`, `cline`,
  `copilot`, `cursor-cli`, `qwen-code`, `continue`, `hermes-agent`, `openclaw`.
- Better terminal tooling: `neovim`, `lazygit`, `zellij`, `gh-dash`, `htop`,
  `lynx`, `oh-my-posh`, `inshellisense`, plus `hunk` and `herdr` (not looked
  up).
- The container matches the host's TUI setup, so there are no per-tool
  decisions to make.
- Extra language runtimes: `jdk`, `maven`, `php`, `rust`. Only a few
  repositories probably need them.

### Downsides

- **It breaks the no-Docker rule.** `pkg/docker.sh`, `exec/docker.sh`,
  `lazydocker`, `ctop`, `dive`, `docker-credential-pass` and `docker-mcp` are
  all in `tui`. `devcontainer.json` deliberately keeps Docker out so agents
  have no route to the host. The tools wouldn't work without the host's socket,
  and they would tempt mounting it, which is root on the host. This is the
  strongest reason not to switch.
- **It weakens the "minimal for agents" design.** A larger image, slower
  builds and pulls, more software to patch, and more that an unattended agent
  could misuse.
- **Some of it is irrelevant in a container.** `ollama`, `rocm`, `amdgpu-top`
  and `litellm` are host-oriented, and the GPU tools can't see a GPU. `aws`,
  `terraform` and `hashicorp` add cloud-credential concerns.
- **More install steps can fail.** Many use `curl | bash`, and one failed step
  can fail the whole image build.
- **Interactive clutter.** `app/pass` and `xpdf-reader` need a human at a
  terminal.

## Recommendation

Do not switch the whole profile to `tui`. Add only `claude`.

1.  Preferred: option 3. Change `dev/claude.sh` to a `cli_step` in the
    bootstrap, release it, bump `BOOTSTRAP_VERSION`, add a changelog entry
    here, and rebuild the base image on the host.
2.  If a quicker, single-repo fix is wanted: option 1. Revisit option 3 later.
3.  If specific TUI tools (eg. neovim, lazygit) are wanted in the container,
    add them individually the same way, rather than taking the whole profile.

Stop-gap inside a running container, which won't survive a rebuild:

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

## Open questions

- Option 1 or option 3?
- Does the `anthropic.claude-code` extension need a separate `claude` on the
  `PATH`, or does it bundle its own binary?
- Are any other `tui` tools wanted in the container?

## Status

Nothing has been changed yet. This file is a plan only.

## TODO: Review what else is mounted

`~/.pi` is now mounted read-write into the workspace devcontainer, so Pi logins
are shared between host and guest. Review the full `mounts` list in
`~/dev/github/personal/.devcontainer/devcontainer.json`:

- Should all of `~/.pi` be shared? Agents in the container can read
  `agent/auth.json`, and can change `agent/extensions/`, which Pi runs on the
  host. Mounting only `auth.json`, or making `extensions/` read-only, would
  narrow this.
- Should the logins of other agents, eg. `~/.claude` and `~/.codex`, be shared
  too?
- Are the existing mounts (Git config, `~/.ssh`, GnuPG) all still needed?
- Pi's Ollama provider points at `127.0.0.1:11434`, which inside the container
  is not the host. Check whether Ollama models are reachable from the guest.
