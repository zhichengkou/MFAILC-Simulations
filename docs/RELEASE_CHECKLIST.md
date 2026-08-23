# Public release checklist

- [ ] Add the thesis title, university, year, and public thesis URL to README.
- [ ] Confirm the author information and affiliation in `AUTHORS.md`.
- [ ] Confirm that MIT is the intended license.
- [ ] Check third-party code provenance before copying any historical script.
- [ ] Run `run("tests/smoke_test.m")` in a clean MATLAB session.
- [ ] Run every script under `examples/` and inspect the figures.
- [ ] Add representative result images only after validating them against the
      thesis equations.
- [ ] Create the GitHub repository using `main` as the default branch.
- [ ] Create a tagged release, for example `v0.1.0`.
- [ ] Archive the release on Zenodo if a citable software DOI is desired.
- [ ] Add the repository link to the project website.
- [ ] Do not label the fixed-gain sensitivity example as the adaptive-gain
      algorithm from the 2024 paper.
