function cfg = defaultConfig()
%DEFAULTCONFIG Default settings for the frequency-domain MFIIC example.

cfg.numSamples = 500;
cfg.numIterations = 100;
cfg.sampleTime = 1e-3;
cfg.noiseAmplitude = 0.02;
cfg.controlSuccessProbability = 0.9;
cfg.feedbackSuccessProbability = 0.9;
cfg.randomSeed = 2026;
cfg.eventThreshold = 0.0;
cfg.divisionTolerance = 1e-10;
cfg.targetRmsError = 1e-2;
end
