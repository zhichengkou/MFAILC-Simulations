%% Compare MFIIC with and without event-based command retention
clearvars;
close all;
clc;

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(projectRoot);

cfg = mfiic.defaultConfig();
t = 1:cfg.numSamples;
reference = 0.5 * sin(t * pi / 200) + 0.25 * sin(t * pi / 100);

% Generate once so both methods see identical noise and packet losses.
rng(cfg.randomSeed, "twister");
randomData.noise = cfg.noiseAmplitude ...
    * randn(cfg.numIterations, cfg.numSamples);
randomData.controlMask = rand(cfg.numIterations, cfg.numSamples) ...
    < cfg.controlSuccessProbability;
randomData.feedbackMask = rand(cfg.numIterations, cfg.numSamples) ...
    < cfg.feedbackSuccessProbability;

baseline = mfiic.run(reference, cfg, false, randomData);
eventBased = mfiic.run(reference, cfg, true, randomData);

figure("Name", "Packet-dropout comparison", "Color", "w");
semilogy(baseline.rmsError, "LineWidth", 1.3);
hold on;
semilogy(eventBased.rmsError, "LineWidth", 1.3);
grid on;
xlabel("Iteration k");
ylabel("RMS tracking error");
legend("MFIIC", "ETM-MFIIC", "Location", "best");
fprintf("ETM acceptance rate: %.2f%%\n", 100 * eventBased.eventRate);
