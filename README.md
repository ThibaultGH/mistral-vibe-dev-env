# mistral-vibe-dev-env

Development environment for [mistral-vibe](https://github.com/mistralai/mistral-vibe)
(Minimal CLI coding agent by Mistral AI), kept separate from the codebase so the
project repo stays clean.

## Layout

```
mistral-vibe-dev-env/
├── ci/cd/
│   └── Dockerfile      # dev container recipe (Python 3.12 + uv, Rust stable + nextest, git, make)
├── mistral-vibe/       # git submodule -> github.com/ThibaultGH/mistral-vibe (fork, origin)
│                      #                -> github.com/mistralai/mistral-vibe (upstream)
├── build/              # out-of-source build dir (volume-mounted into the container, gitignored)
├── cache/              # uv / cargo / rustup caches (volume-mounted, gitignored)
└── docker-compose.yml  # build & run the container
```

## Usage

```bash
git clone --recurse-submodules <this repo>
docker compose build        # build the dev image
docker compose up -d        # start the container
docker compose exec dev bash
```

Inside the container, the source is at `/workspace/mistral-vibe`, build artifacts
go to `/workspace/build` and survive image rebuilds.

Typical work (from `/workspace/mistral-vibe`):

```bash
uv sync                     # install dependencies from uv.lock (dev group included)
make run                    # debug build + run the CLI
make test                   # full test suite
make build                  # optimized release build
```

### Adding a dev tool

Do **not** install tools ad hoc inside the running container. Edit
`ci/cd/Dockerfile` and rebuild:

```bash
docker compose build && docker compose up -d
```

### Updating the submodule (syncing with upstream)

```bash
cd mistral-vibe
git fetch upstream
git merge upstream/main        # then push to your fork: git push origin main
cd ..
git add mistral-vibe           # record the new submodule commit
git commit -m "Update mistral-vibe submodule"
```
