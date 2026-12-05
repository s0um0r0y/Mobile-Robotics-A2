# MR26 Assignment 2

Three Jupyter notebooks cover 3D point-cloud registration, joint camera and map estimation, and 2D pose-graph optimization.

## Q1 · Point-cloud registration with SVD

Implemented SVD-based rigid alignment for known correspondences and verified the determinant correction on a mirrored cloud. For unknown correspondences, implemented iterative closest point (ICP) with nearest-neighbor matching. [Q1 notebook](MR26_Assignment_2_Q1.ipynb)

In the saved run, ICP converged in 41 iterations to a rotation error of 0.075° and a matched-pair RMSE of 0.00852 in units of the object's radius. In the sweep in 15° steps, 90° was the largest starting angle that met the 2° final-error threshold, and 105° was the first failure.

| ICP alignment | Starting rotation sweep |
| --- | --- |
| ![Animation of the source point cloud moving into alignment with the target](results/q1_icp.gif) | ![Rotation error and matched-pair RMSE versus starting angle, with the first failure at 105 degrees](results/q1_icp_sweep.png) |

## Q2 · SE(3) optimization and ICP-SLAM

Implemented Gauss–Newton on SE(3) in NumPy, checked the left and right pose-update Jacobians with finite differences, and compared the result with the SVD solution. Used LieTorch and PyTorch to compare Gauss–Newton and Adam for two-scan registration, then jointly optimized the poses of 12 scans and a 300-point map with the first pose fixed. [Q2 notebook](MR26_Assignment_2_Q2.ipynb)

Joint optimization reduced translation error for 10 of the 11 free camera poses in the saved run. The notebook visualizes Jacobian and Hessian sparsity and finds six near-zero eigenvalues when all poses are free. The bonus compares the full normal-equation solve with Schur complement elimination for maps of 300 and 1,000 points.

![Ground-truth, odometry, and jointly optimized camera poses alongside the true and estimated 3D maps](results/q2_icp_slam_map.png)

## Q3 · Pose-graph optimization with g2o

Built and optimized a 120-pose figure-eight graph. Compared odometry-chain and zero initialization, tested the effect of fixing a reference pose, and evaluated Huber and Cauchy kernels against false loop closures. The NumPy Gauss–Newton bonus matched g2o's final χ² to within 0.001. [Q3 notebook](MR26_Assignment_2_Q3.ipynb)

| Initial odometry chain | Optimized from the odometry chain |
| --- | --- |
| ![Absolute pose error along the initial odometry trajectory](results/evo/ape_map_odometry_chain_initial_of_3.2.png) | ![Absolute pose error along the optimized trajectory](results/evo/ape_map_optimized_motion_model_start.png) |

The plots show translational absolute pose error (APE) against ground truth and use separate color scales. The table reports APE before and after rigid alignment to ground truth, along with one-frame relative pose error (RPE). [Full evo metrics](results/evo/metrics/q3_5_comparison.csv)

| Trajectory | APE RMSE (m) | Aligned APE RMSE (m) | RPE RMSE (m) |
| --- | ---: | ---: | ---: |
| Initial odometry chain | 3.279 | 1.766 | 0.074 |
| Optimized from odometry | 0.286 | 0.116 | 0.070 |
| Optimized from zero | 10.530 | 4.030 | 0.439 |
| Optimized without an explicit `FIX` | 5.154 | 0.116 | 0.070 |
| Wrong loop closures, no kernel | 3.865 | 2.655 | 0.173 |
| Wrong loop closures, Cauchy kernel | 0.304 | 0.114 | 0.070 |

## Setup

The notebooks use Python 3.11 with NumPy, SciPy, Matplotlib, Open3D, PyTorch, LieTorch, evo and Jupyter. Q3 also uses the `g2o` command-line tool. `pyproject.toml` and `uv.lock` define the Python environment, and `flake.nix` provides Python, uv, g2o and a C++ compiler.

### With Nix on Linux or a Mac with Apple silicon

Install Nix with flakes enabled and run these commands from the repository root. [Determinate installer](https://github.com/DeterminateSystems/nix-installer)

```bash
nix develop
jupyter lab
```

The first `nix develop` downloads PyTorch and Open3D and compiles LieTorch, which takes several minutes. On a Mac it also compiles g2o. Later runs start in seconds. The packages go in `.venv/` in this folder.

### Without Nix

1. Install uv and a C++ compiler (`build-essential` on Ubuntu, `xcode-select --install` on a Mac). [uv installation guide](https://docs.astral.sh/uv/getting-started/installation/)
2. In this folder run `uv sync`, then `source .venv/bin/activate` and `jupyter lab`.
3. For Q3, build g2o from source and put its `bin/` on your `PATH`. [g2o build instructions](https://github.com/RainerKuemmerle/g2o#compilation)

On Windows, use WSL and follow the Linux steps.

### Check the environment

```bash
python -c "import torch, open3d, lietorch, evo; print('ok')"
g2o 2>&1 | head -1
```
