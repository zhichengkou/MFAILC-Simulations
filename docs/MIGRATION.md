# Migration from the thesis workspace

The original workspace contains many exploratory copies. They remain outside
this public repository so the research record is preserved without publishing
duplicate or incomplete scripts.

| Original script family | Public implementation |
|---|---|
| `MFAILC.m` | `mfailc.run("mfailc", ...)` |
| `HOAILC.m` / `HOMFAILC.m` | `mfailc.run("homfailc", ...)` |
| `ETM_of_MFAILC.m` / `TB_MFAILC` scripts | `mfailc.run("tb-mfailc", ...)` |
| `Compare_3_method.m` | `examples/compare_nonlinear_methods.m` |
| `Gain_MFAILC.m` | `examples/gain_sensitivity.m` |
| `varying_length_MFAILC.m` | `examples/variable_trial_length.m` |
| `datadropout_MFIIC.m` | `mfiic.run` and `examples/compare_packet_dropout.m` |

## Not yet migrated

| Research contribution | Historical source | Status |
|---|---|---|
| Hybrid inversion/time-reversal MFILC | `Hybrid-MFILC原程序` | Planned |
| Publication-specific adaptive-gain MFIIC | `Gain_MFIIC.m`, `Adaptive_gain_TC.m` | Planned |
| Full event-triggered historical data pool | Data-dropout and varying-length scripts | Simplified command-retention example only |

## Intentional corrections

- Each algorithm has independent `u`, `y`, `e`, and `phi` state.
- All arrays are preallocated with the dimensions actually used.
- RMS normalization uses the number of time samples, not the largest matrix
  dimension.
- Compared methods receive identical random disturbances and dropout masks.
- Random seeds and repetitive/nonrepetitive noise are explicit configuration.
- Packet success probability is identical across compared methods.
- Near-zero frequency bins use a numerical tolerance.
- Plot legends are generated from the methods that are actually plotted.
- Test-based nonlinear methods are named `tb-*` rather than being conflated
  with event-triggered data-pool methods.
- The incomplete physical-plant fragment in the historical varying-length
  script is replaced by a varying horizon around the documented nonlinear
  plant.

These corrections mean the cleaned results may not exactly reproduce plots
created by a historical script containing one of the issues above. Retain the
original workspace privately when exact provenance of an old figure is needed.
