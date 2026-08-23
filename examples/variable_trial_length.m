%% MFAILC with reproducible varying trial lengths
clearvars;
close all;
clc;

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(projectRoot);

cfg = mfailc.defaultConfig();
rng(cfg.randomSeed, "twister");
cfg.variableTrialLengths = randi( ...
    [cfg.numTimeSteps - 9, cfg.numTimeSteps], cfg.numIterations, 1);
yd = mfailc.referenceTrajectory(cfg.numTimeSteps);
noise = mfailc.noiseSamples(cfg);
result = mfailc.run("mfailc", yd, noise, cfg);

figure("Name", "Varying trial length", "Color", "w");
tiledlayout(2, 1, "TileSpacing", "compact");
nexttile;
stairs(result.trialLengths, "LineWidth", 1.2);
grid on;
ylabel("Trial length");
nexttile;
semilogy(result.rmsError, "LineWidth", 1.2);
grid on;
xlabel("Iteration k");
ylabel("RMS tracking error");
