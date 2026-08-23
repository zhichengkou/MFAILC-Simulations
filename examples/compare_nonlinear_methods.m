%% Compare nonlinear ILC methods under identical conditions
clearvars;
close all;
clc;

projectRoot = fileparts(fileparts(mfilename("fullpath")));
addpath(projectRoot);

cfg = mfailc.defaultConfig();
cfg.numIterations = 100;
cfg.noiseAmplitude = 0.05;
cfg.noiseMode = "repetitive";
cfg.randomSeed = 2026;
cfg.testThreshold = 1e-4;

yd = mfailc.referenceTrajectory(cfg.numTimeSteps);
noise = mfailc.noiseSamples(cfg);
methods = ["homfailc", "mfailc", "asl-pd", "tb-homfailc"];
labels = ["HOMFAILC", "MFAILC", "ASL-PD-ILC", "TB-HOMFAILC"];
results = cell(size(methods));

for i = 1:numel(methods)
    results{i} = mfailc.run(methods(i), yd, noise, cfg);
end

colors = lines(numel(methods));
figure("Name", "Nonlinear method comparison", "Color", "w");
tiledlayout(1, 2, "TileSpacing", "compact");

nexttile;
plot(0:cfg.numTimeSteps, yd, "k--", "LineWidth", 1.5);
hold on;
for i = 1:numel(methods)
    plot(0:cfg.numTimeSteps, results{i}.y(end, :), ...
        "Color", colors(i, :), "LineWidth", 1.3);
end
grid on;
xlabel("Time step t");
ylabel("Output");
legend(["Reference", labels], "Location", "best");

nexttile;
for i = 1:numel(methods)
    semilogy(1:cfg.numIterations, results{i}.rmsError, ...
        "Color", colors(i, :), "LineWidth", 1.3);
    hold on;
end
grid on;
xlabel("Iteration k");
ylabel("RMS tracking error");
legend(labels, "Location", "best");

fprintf("Final RMS errors:\n");
for i = 1:numel(methods)
    fprintf("  %-14s %.6g\n", labels(i), results{i}.rmsError(end));
end
fprintf("Test-based update acceptance rate: %.2f%%\n", ...
    100 * results{end}.acceptanceRate);
