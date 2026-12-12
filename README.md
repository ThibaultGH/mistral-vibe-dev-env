# mistral-vibe-dev-env

Development environment for [mistral-vibe](https://github.com/mistralai/mistral-vibe)
(Minimal CLI coding agent by Mistral AI), kept separate from the codebase so the
project repo stays clean.

## Layout

```
mistral-vibe-dev-env/
├── run.sh              # build the dev image (if needed) + drop into a shell in the container
├── ci/cd/
│   └── Dockerfile      # dev container recipe (Python 3.12 + uv, Rust stable + nextest, git, make)
├── mistral-vibe/       # git submodule -> github.com/ThibaultGH/mistral-vibe (fork, origin)
│                      #                -> github.com/mistralai/mistral-vibe (upstream)
├── build/              # out-of-source build dir (volume-mounted into the container, gitignored)
├── cache/              # uv / cargo / rustup caches (volume-mounted, gitignored)
└── scratch/            # local snippets, tests, notes — anything that must not pollute the codebase
```

## Usage

```bash
git clone --recurse-submodules <this repo>
./run.sh                # builds the image on first run, then gives a terminal in the container
```

Inside the container, the source is at `/workspace/mistral-vibe`, build artifacts
go to `/workspace/build` and survive image rebuilds, tool caches live in
`/workspace/cache`.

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
