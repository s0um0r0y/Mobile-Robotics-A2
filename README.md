# Assignment 2: setup

You need Python 3.11 with NumPy, SciPy, Matplotlib, Open3D, PyTorch, LieTorch, evo and Jupyter, plus the `g2o` command line tool. `pyproject.toml` and `uv.lock` pin every Python package. `flake.nix` adds Python, uv, g2o and a C++ compiler.

## With Nix (Linux, or a Mac with Apple silicon)

Install Nix with flakes enabled, for example with the [Determinate installer](https://github.com/DeterminateSystems/nix-installer). Then, in this folder:

```bash
nix develop
jupyter lab
```

The first `nix develop` downloads PyTorch and Open3D and compiles LieTorch, which takes several minutes. On a Mac it also compiles g2o. Later runs start in seconds. The packages go in `.venv/` in this folder.

## Without Nix

1. Install [uv](https://docs.astral.sh/uv/getting-started/installation/) and a C++ compiler (`build-essential` on Ubuntu, `xcode-select --install` on a Mac).
2. In this folder run `uv sync`, then `source .venv/bin/activate` and `jupyter lab`.
3. Build g2o from [source](https://github.com/RainerKuemmerle/g2o#compilation) and put its `bin/` on your `PATH`. Only Q3 needs it.

On Windows, use WSL and follow the Linux steps.

## Check

```bash
python -c "import torch, open3d, lietorch, evo; print('ok')"
g2o 2>&1 | head -1
```
