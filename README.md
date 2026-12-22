# Synauta Homebrew tap

Homebrew distribution of the [Synauta](https://github.com/synauta/synauta) connection client.
This is an independent repository maintained by the Synauta project. It is not a fork of the personal `jessysw/homebrew-tap`, which continues to host Contitext and other projects separately.

## Install

```sh
brew install synauta/tap/synauta
synauta --version
```

The formula currently packages stable **0.4.2**, the same connector published as `synauta@0.4.2` on npm. It includes the CLI, runner, ACP integration and protocol contracts. It does not install a Synauta server, database or vendor agent.

Homebrew supplies Node.js. The current connector supports Node 24.22.1+ in the 24.x line and Node 26.x; the formula is tested against Homebrew's current Node 26 release. The CI workflow targets Apple Silicon macOS and x86-64 Linux. Other Homebrew platforms are not covered by this tap's installation checks; npm remains available on supported Node platforms.

Avoid installing both npm and Homebrew copies of the `synauta` command on the same PATH. If you already use npm, you can continue using it. Check `command -v synauta` when changing installation methods; Homebrew does not replace another package manager's executable with force.

## Connect an existing agent

On the computer where the agent is already configured, run this from the folder you want it to work in:

```sh
synauta connect https://your-synauta-server.example
```

Select Codex, Claude Code, Hermes or a custom ACP program, then confirm its executable and working directory. The command prints a link and a fingerprint: open the link in a browser signed in to Synauta, on any device, check that the computer and fingerprint match, and approve. The same command reconnects a disconnected computer. Existing agents keep their own accounts, models, tools, permissions and billing. Installation alone does not pair a computer, register an agent or start a background connection.

Use the [client setup guide](https://github.com/synauta/synauta/blob/main/docs/npm-runner.md) for the full workflow. A 0.4.2 server accepts only 0.4 connectors, so upgrade a connector from an earlier release before its server. Restart the existing connection after upgrading; supported connections keep their credentials. The stable formula does not follow npm prerelease channels automatically.

## Upgrade and remove

```sh
brew update
brew upgrade synauta
brew test synauta/tap/synauta
brew uninstall synauta
```

Wait for current work to finish, then stop and restart an existing connection when upgrading its executable.

`synauta --version` prints only the installed version; `synauta version` shows the commit, build time and supported protocol. In the web app, check **Agents & connections** for the actual running version.

`synauta upgrade` previews the detected command and `synauta upgrade --yes` can upgrade this installation and restart its owned services. Foreground connections still require a manual restart. See the [upgrade guide](https://github.com/synauta/synauta/blob/main/docs/upgrading.md).

Keep connection configuration, credentials and working directories outside Homebrew's installation prefix. Formula installation and removal do not modify those files.

## Repository and license boundary

| Repository | Purpose | License |
| --- | --- | --- |
| `synauta/synauta` | Product source and npm/server releases | Package-specific licenses in ADR-0007 |
| `synauta/homebrew-tap` | Formula, installation checks and distribution instructions | AGPL-3.0-only |
| Private hosted operations repository | Deployment configuration and runbooks | Proprietary; not required for this installation |

The npm connector is AGPL-3.0-only and retains its Apache-2.0 components, license texts, NOTICE files and corresponding-source link. Packaging does not relicense upstream software. See [ADR-0007](https://github.com/synauta/synauta/blob/main/docs/adr/0007-licensing.md).

## Maintenance

To propose a stable update, run `python3 scripts/update-formula.py X.Y.Z`, review the diff and open a pull request. The updater verifies the official npm tarball's integrity, version, license and dependency lock before updating the formula checksum. Both platform checks must pass before merging a formula update.

This initial tap uses reviewed update PRs. There is no cross-repository publishing token, scheduled updater or automatic npm promotion. Changes to a release channel or publishing authorization are separate maintainer decisions.

External contributions remain blocked by the CI contribution gate while the project's CLA agreement review is pending. It does not claim that an external contributor has signed an agreement.

The trusted default-branch CLA workflow runs after Formula CI and checks the exact PR revision. It never executes PR code or consumes PR artifacts/caches with write permissions. If GitHub does not associate a PR number with a run, the required gate remains blocked; a maintainer can dispatch the trusted workflow with the PR number and exact head SHA. The repository does not enable `pull_request_target`.

GitHub can omit the PR association when rerunning CI after the PR has been merged. Validate automatic contribution checks while the PR is open. For a historical recheck, dispatch **CLA gate** on `main` with the original PR number and exact head SHA; the same attribution policy still applies.

This project-maintained tap is not part of Homebrew/core.
