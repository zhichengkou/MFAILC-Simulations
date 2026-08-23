# Contributing

Bug reports and reproducibility improvements are welcome.

1. Open an issue describing the algorithm, parameters, MATLAB version, random
   seed, and expected behavior.
2. Keep reusable code in the `+mfailc` or `+mfiic` package and plotting code in
   `examples`.
3. Do not compare methods with different noise or dropout realizations unless
   that difference is the subject of the experiment.
4. Add a deterministic assertion to `tests/smoke_test.m` for bug fixes.
5. Run `run("tests/smoke_test.m")` before submitting a change.

Use `tb-*` for test-based candidate acceptance and reserve `etm-*` for a
documented event-triggering function. Do not use `HOMFAILC` as a synonym for
hybrid MFILC.

Please do not commit generated `.mat` or `.fig` files. Small reference datasets
may be proposed in an issue when they are necessary for validation.
