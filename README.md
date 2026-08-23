# Data-Robust Model-Free Iterative Learning Control

MATLAB code and reproducible simulations accompanying the
[Data-Robust Model-Free Iterative Learning Control research project](https://zhichengkou.github.io/robust-ilc-research-site/).

The current release implements test-based model-free adaptive iterative
learning control (TB-MFAILC), MFAILC/HOMFAILC baselines, ASL-PD-ILC, and a
simplified frequency-domain MFIIC packet-dropout example.

This repository is a cleaned and documented release of simulation code
developed during a master's research project. The public version separates
algorithms from experiments, uses deterministic random seeds, and evaluates
all compared methods under identical disturbances.

> **Scope note:** the hybrid MFILC and publication-specific adaptive-gain MFIIC
> algorithms described on the project website have not yet been migrated into
> this cleaned repository. Fixed-gain sensitivity is not presented as the
> adaptive-gain method from the paper.

## Included methods and experiments

- MFAILC and high-order MFAILC (HOMFAILC)
- Test-based MFAILC and test-based HOMFAILC
- ASL-PD-ILC baseline
- Frequency-domain MFIIC with two-channel Bernoulli packet dropout
- Repetitive and nonrepetitive disturbances
- Fixed learning-gain sensitivity
- Varying trial lengths

## Requirements

- MATLAB R2021a or newer; tested with MATLAB R2023a
- No additional toolbox is required by the cleaned implementation

The historical scripts used Control System Toolbox and Statistics and Machine
Learning Toolbox in several experiments. The public implementation replaces
those dependencies with explicit filter coefficients and seeded Bernoulli
samples.

## Quick start

Clone the repository, open MATLAB in the repository root, and run:

```matlab
startup
run("examples/compare_nonlinear_methods.m")
```

Other examples:

```matlab
run("examples/gain_sensitivity.m")
run("examples/variable_trial_length.m")
run("examples/compare_packet_dropout.m")
```

Run the deterministic smoke tests with:

```matlab
run("tests/smoke_test.m")
```

## Minimal API example

```matlab
cfg = mfailc.defaultConfig();
cfg.numIterations = 100;
cfg.noiseAmplitude = 0.05;
cfg.noiseMode = "repetitive";
cfg.randomSeed = 2026;

yd = mfailc.referenceTrajectory(cfg.numTimeSteps);
noise = mfailc.noiseSamples(cfg);
result = mfailc.run("tb-homfailc", yd, noise, cfg);

semilogy(result.rmsError)
xlabel("Iteration k")
ylabel("RMS tracking error")
```

Supported nonlinear methods are `mfailc`, `homfailc`, `tb-mfailc`,
`tb-homfailc`, and `asl-pd`. Here `tb` means that a candidate trial is tested
against the tracking objective before its control update is retained.

## Repository layout

```text
MFAILC-Simulations/
|-- +mfailc/       Nonlinear plant and ILC implementations
|-- +mfiic/        Frequency-domain MFIIC and packet-dropout model
|-- examples/      Reproducible experiments and plots
|-- tests/         Deterministic smoke tests
|-- docs/          Algorithm notes and migration information
|-- CITATION.cff   Software citation metadata
`-- LICENSE        MIT License
```

## Reproducibility and fair comparison

Each example generates random data once and supplies the same realization to
every compared method. RMS error is computed over time samples of a single
trial:

```matlab
rmsError(k) = sqrt(mean(error(k,:).^2));
```

The nonlinear examples distinguish repetitive disturbances, which are fixed
across trials, from nonrepetitive disturbances. Packet dropout is applied to
both the control and feedback channels with configurable success
probabilities.

Each result also reports the RMS control-input update between trials and the
first iteration reaching `cfg.targetRmsError`:

```matlab
result.controlUpdateRms
result.iterationsToTarget
```

See [docs/ALGORITHMS.md](docs/ALGORITHMS.md) for equations and implementation
details and [docs/MIGRATION.md](docs/MIGRATION.md) for the relationship to the
original thesis scripts.

## Citation

If you use this code, cite the software release and the publication associated
with the experiment you reproduce:

1. [Test-based MFAILC with strong robustness](https://doi.org/10.1080/00207721.2023.2169057)
2. [Hybrid-based MFILC with optimal performance](https://doi.org/10.1080/00207721.2023.2226678)
3. [Model-free inversion-based ILC with adaptive gain](https://doi.org/10.1002/oca.3156)

Copy-ready BibTeX entries are available in
[`docs/REFERENCES.bib`](docs/REFERENCES.bib). Only the first publication has a
cleaned publication-specific nonlinear implementation in the current release;
the other entries document the broader research project and planned migration.

## License

Released under the [MIT License](LICENSE). Verify that this license is
compatible with any third-party code retained from earlier projects before
adding that code to this repository.

## 中文说明

本仓库是硕士阶段数据鲁棒模型无关迭代学习控制研究的公开整理版。当前版本实现了测试型 MFAILC、MFAILC/HOMFAILC 对比算法、ASL-PD-ILC 和简化的数据丢包 MFIIC 示例。Hybrid MFILC 与论文中的迭代自适应增益算法尚未完成规范化迁移，因此 README 不将固定增益敏感性实验表述为自适应增益算法。代码已修正 RMS 归一化问题，并保证对比方法使用相同的噪声和丢包序列。
