function cfg = defaultConfig()
%DEFAULTCONFIG Default configuration for the nonlinear ILC examples.

cfg.numTimeSteps = 100;
cfg.numIterations = 100;
cfg.lambda = 0.6;
cfg.rho = 1.0;
cfg.mu = 0.1;
cfg.eta = 0.6;
cfg.phiInitial = 10.0;
cfg.phiResetThreshold = 1e-3;
cfg.highOrderWeights = [0.4, 0.2, 0.2];
cfg.noiseAmplitude = 0.0;
cfg.noiseMode = "repetitive";
cfg.randomSeed = 2026;
cfg.testThreshold = 0.0;
cfg.targetRmsError = 1e-2;
cfg.learningGain = 1.0;
cfg.learningGainDecay = 0.0;
cfg.variableTrialLengths = [];
end
