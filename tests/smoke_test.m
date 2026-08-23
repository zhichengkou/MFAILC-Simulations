%% Basic deterministic smoke tests
clearvars;
projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(projectRoot);

cfg = mfailc.defaultConfig();
cfg.numIterations = 8;
cfg.numTimeSteps = 100;
yd = mfailc.referenceTrajectory(cfg.numTimeSteps);
noise = mfailc.noiseSamples(cfg);

methods = ["mfailc", "homfailc", "tb-mfailc", ...
    "tb-homfailc", "asl-pd"];
for method = methods
    result = mfailc.run(method, yd, noise, cfg);
    assert(isequal(size(result.y), [cfg.numIterations, 101]));
    assert(all(isfinite(result.rmsError)));
    assert(all(result.rmsError >= 0));
    assert(isequal(size(result.controlUpdateRms), [cfg.numIterations, 1]));
    assert(all(result.controlUpdateRms >= 0));
end

dropCfg = mfiic.defaultConfig();
dropCfg.numIterations = 5;
dropCfg.numSamples = 100;
t = 1:dropCfg.numSamples;
reference = 0.5 * sin(t * pi / 50);
dropResult = mfiic.run(reference, dropCfg, true);
assert(isequal(size(dropResult.output), [5, 100]));
assert(all(isfinite(dropResult.rmsError)));
assert(all(isfinite(dropResult.controlUpdateRms)));

disp("All smoke tests passed.");
