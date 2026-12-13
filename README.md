# mistral-vibe-dev-env

Development environment for [mistral-vibe](https://github.com/mistralai/mistral-vibe)
(Minimal CLI coding agent by Mistral AI), kept separate from the codebase so the
project repo stays clean.

## Layout

```
~/Projects/mistral-vibe-dev-env/   # this repo
├── run.sh              # build the dev image (if needed) + drop into a shell in the container
├── ci/cd/
│   └── Dockerfile      # dev container recipe (Python 3.12 + uv, Rust stable + nextest, git, make)
├── mistral-vibe/       # git submodule -> github.com/ThibaultGH/mistral-vibe (fork, origin)
│                      #                -> github.com/mistralai/mistral-vibe (upstream)
└── cache/              # uv cache, cargo registry, container HOME (gitignored, survives rebuilds)

~/Builds/mistral-vibe/               # out-of-source build dir (cargo target, uv venv), survives rebuilds
```

## Usage

```bash
git clone --recurse-submodules <this repo>
./run.sh                # builds the image on first run, then gives a terminal in the container
```

Inside the container, the full dev-env repo is mounted at `/workspace`: the source
at `/workspace/mistral-vibe`, build artifacts in `/workspace/build` (the host's
`~/Builds/mistral-vibe`), tool caches and HOME in `/workspace/cache`. The host's
`~/.vibe` is mounted over the container's `~/.vibe`, so the vibe CLI running
inside (preinstalled in the image) sees the same skills, rules, sessions and
config as on the host.

The container gets explicit resources: all host threads (`--cpus=nproc`),
half the host RAM (`--memory`), and full GPU access (`--gpus all`). GPU
passthrough requires the
[nvidia container toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/)
on the host:

```bash
sudo apt install nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker && sudo systemctl restart docker
```

Typical work (from `/workspace/mistral-vibe`):

```bash
uv sync                     # install dependencies from uv.lock (dev group included)
make run                    # debug build + run the CLI
make test                   # full test suite
make build                  # optimized release build
```

One-off commands without an interactive shell:

```bash
./run.sh make test          # run a single command in the container
NO_BUILD=1 ./run.sh         # skip the image build (fast path)
```

### Adding a dev tool

Do **not** install tools ad hoc inside the running container. Edit
`ci/cd/Dockerfile` and rebuild — the next `./run.sh` rebuilds the image
automatically.

### Updating the submodule (syncing with upstream)

```bash
cd mistral-vibe
git fetch upstream
git merge upstream/main        # then push to your fork: git push origin main
cd ..
git add mistral-vibe           # record the new submodule commit
git commit -m "Update mistral-vibe submodule"
```
