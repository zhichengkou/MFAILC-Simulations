%% Sensitivity of MFAILC to the learning gain
clearvars;
close all;
clc;

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(projectRoot);

cfg = mfailc.defaultConfig();
cfg.randomSeed = 2026;
yd = mfailc.referenceTrajectory(cfg.numTimeSteps);
noise = mfailc.noiseSamples(cfg);
gains = [0.6, 0.8, 1.0, 1.2, 1.4];

figure("Name", "Learning gain sensitivity", "Color", "w");
for i = 1:numel(gains)
    cfg.learningGain = gains(i);
    result = mfailc.run("mfailc", yd, noise, cfg);
    semilogy(result.rmsError, "LineWidth", 1.2);
    hold on;
end
grid on;
xlabel("Iteration k");
ylabel("RMS tracking error");
legend("gain=" + string(gains), "Location", "best");
