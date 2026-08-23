function noise = noiseSamples(cfg)
%NOISESAMPLES Generate reproducible repetitive or nonrepetitive noise.

rng(cfg.randomSeed, "twister");
K = cfg.numIterations;
N = cfg.numTimeSteps;

switch lower(string(cfg.noiseMode))
    case "repetitive"
        oneTrial = cfg.noiseAmplitude * randn(1, N);
        noise = repmat(oneTrial, K, 1);
    case "nonrepetitive"
        noise = cfg.noiseAmplitude * randn(K, N);
    otherwise
        error("mfailc:InvalidNoiseMode", ...
            "noiseMode must be 'repetitive' or 'nonrepetitive'.");
end
end
