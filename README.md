# Hub CLI extensions

Extensions are scripts written to extend [Hub CLI] functionality.

## Description

Extensions usually reside in `~/.hubctl/` directory (legacy `~/.hub/` is still searched) and are installed there with `hubctl extensions install` command. Extensions follow simple calling convention where hubctl searches for `<extension-name>` by looking for a `hubctl-<extension-name>` and then a `hub-<extension-name>` executable in `./.hubctl/`, `./.hub/`, `$HUBCTL_EXTENSIONS` / `$HUB_EXTENSIONS` (could be a relative path), `~/.hubctl/`, `~/.hub/`, `/usr/local/share/{hubctl,hub}`, `/usr/share/{hubctl,hub}`, and finally in `$PATH`. Exit code of hubctl is that of the extension; stdin, stdout, stderr are passed through.

Scripts in this repository are named `hubctl-*`. For old `hub` binaries a `hub-<name>` symlink to each `hubctl-<name>` script is kept (symlinks survive `hubctl extensions install`, which is a `git clone`; on platforms without symlink support the `hubctl-*` names are still found first). Inside a script, call the CLI via `${HUBCTL:-${HUB:-hubctl}}` - hubctl exports `HUBCTL` and `HUB` (path to the running binary) to extensions and components, together with `HUB_ELABORATE`, `HUB_STATE` and `HUB_COMPONENTS_BASEDIR` to components of `deploy`/`undeploy`/`backup`.

### Working directory `.hubctl/`

Scripts keep stack configuration (`env/`, `<domain>.state`, `<domain>.elaborate`, `backups/`, `profiles/`) in `$HUB_WORKDIR/.hubctl/`. A legacy `.hub/` directory created by older versions keeps being used as long as `.hubctl/` does not exist (a one-time notice is printed); to migrate run `mv .hub .hubctl`. If both exist, `.hubctl/` wins. The helper `bin/hubdir [WORKDIR]` prints the directory to use - call it instead of hard-coding either name.

### Compatibility contract

`hubctl-extensions.yaml` in the repository root declares `version` of the extensions set and `minHubctl`, the oldest hubctl these extensions work with. hubctl warns when it is older than `minHubctl`.

The former SuperHub SaaS `api` extensions (`hub-api-*`, `hub-kubeconfig`, `hub-show-secret`, token based `hubctl-ls`) were removed together with the `hubctl api` command. Use native `hubctl kubeconfig <state>` to produce a kubeconfig.

There are some extensions well-known to Hub CLI:

- toolbox
- pull
- ls
- show
- configure
- stack

Well-known extensions can be called directly via `hubctl <extension name>`. Extensions whose names are not compiled into Hub CLI binary can be called via `hubctl ext <extension-name>`.

Extensions search algorithm is greedy. When `hubctl <extension name> <probably sub-command> <arg1> <-flag> <arg2>` is called, then Hub CLI searches for, in order:

- `hubctl-<extension name>-<probably sub-command>-<arg1>` `[-flag <arg2>]`
- `hubctl-<extension name>-<probably sub-command>` `[<arg1> <-flag> <arg2>]`
- `hubctl-<extension name>` `[<probably sub-command> <arg1> <-flag> <arg2>]`

CLI flags and arguments are not parsed by Hub CLI - they are passed as is to the extension. To set Hub CLI logging level to _debug_ use:

```shell
HUB_DEBUG=1 hubctl ext ...
```

Not all extensions supports all Hub CLI global flags, like `--debug`, `trace`, or `--force`. It's recommended to still parse those flags and ignore if not implemented.

## Requirements

Hub CLI Extensions require:

- `bash` and `curl`;
- [jq] 1.6 or newer;
- [yq v4] - **mikefarah/yq 4.16 or newer** (Go binary; `yq e ...`, `-o=json`). This is **not** the `yq` that Debian/Ubuntu (`apt install yq`) and `pip install yq` provide: that is a different tool (a Python jq wrapper, v3.x) and the scripts fail with confusing errors such as `jq: Unknown option -o`. Install the release binary from the mikefarah/yq page (or `brew install yq`), make sure it comes first in `PATH`, and check that `yq --version` mentions mikefarah (distribution packages of the same name may be the other tool);
- [kubectl].

Optionally install [AWS CLI], [eksctl] and [Node.js], [NPM] for `hubctl pull` extension.

`./check-tools` (run by `hubctl extensions install|update` via `post-install`) verifies the tools and reports the wrong `yq` flavor explicitly; `hubctl doctor` lists the tools on `PATH` too.

[Hub CLI]: https://github.com/arkadijs/hubctl
[AWS CLI]: https://aws.amazon.com/cli/
[kubectl]: https://kubernetes.io/docs/reference/kubectl/overview/
[eksctl]: https://eksctl.io
[jq]: https://stedolan.github.io/jq/
[yq v4]: https://github.com/mikefarah/yq
[Node.js]: https://nodejs.org
