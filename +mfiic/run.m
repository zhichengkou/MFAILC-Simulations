function result = run(reference, cfg, eventEnabled, randomData)
%RUN Frequency-domain MFIIC with two-channel Bernoulli packet dropout.

arguments
    reference (1,:) double
    cfg (1,1) struct
    eventEnabled (1,1) logical = false
    randomData (1,1) struct = struct()
end

N = cfg.numSamples;
K = cfg.numIterations;
if numel(reference) ~= N
    error("mfiic:SizeMismatch", "reference must contain numSamples values.");
end

if isempty(fieldnames(randomData))
    rng(cfg.randomSeed, "twister");
    randomData.noise = cfg.noiseAmplitude * randn(K, N);
    randomData.controlMask = rand(K, N) < cfg.controlSuccessProbability;
    randomData.feedbackMask = rand(K, N) < cfg.feedbackSuccessProbability;
end

requiredSize = [K, N];
fields = ["noise", "controlMask", "feedbackMask"];
for field = fields
    if ~isequal(size(randomData.(field)), requiredSize)
        error("mfiic:SizeMismatch", "%s must be K-by-N.", field);
    end
end

% Coefficients of the discrete plant used in the original simulations.
numPlant = -0.03 * conv(conv([1, -1.664], [1, -0.648]), [1, 0.036]);
denPlant = conv([1, -1.804, 0.835], [1, -1.559, 0.764]);

command = zeros(K + 1, N);
applied = zeros(K, N);
output = zeros(K, N);
errorSignal = zeros(K, N);
rmsError = zeros(K, 1);
maxError = zeros(K, 1);
eventAccepted = true(K, 1);
command(1, :) = reference;
bestRms = inf;
bestCommand = command(1, :);
referenceSpectrum = fft(reference);

for k = 1:K
    if k == 1
        previousApplied = zeros(1, N);
    else
        previousApplied = applied(k - 1, :);
    end

    mask = randomData.controlMask(k, :);
    applied(k, :) = mask .* command(k, :) + (~mask) .* previousApplied;
    output(k, :) = filter(numPlant, denPlant, applied(k, :)) ...
        + randomData.noise(k, :);
    errorSignal(k, :) = reference - output(k, :);
    rmsError(k) = sqrt(mean(errorSignal(k, :).^2));
    maxError(k) = max(abs(errorSignal(k, :)));

    inputSpectrum = fft(applied(k, :));
    outputSpectrum = fft(output(k, :));
    safe = abs(outputSpectrum) > cfg.divisionTolerance;
    updatedSpectrum = inputSpectrum;
    updatedSpectrum(safe) = inputSpectrum(safe) ./ outputSpectrum(safe) ...
        .* referenceSpectrum(safe);
    proposedCommand = real(ifft(updatedSpectrum));

    if eventEnabled && k > 1 ...
            && rmsError(k) > bestRms - cfg.eventThreshold
        eventAccepted(k) = false;
        proposedCommand = bestCommand;
    else
        bestRms = min(bestRms, rmsError(k));
        bestCommand = proposedCommand;
    end

    feedbackMask = randomData.feedbackMask(k, :);
    command(k + 1, :) = feedbackMask .* proposedCommand ...
        + (~feedbackMask) .* command(k, :);
end

result.reference = reference;
result.command = command(1:K, :);
result.appliedInput = applied;
result.output = output;
result.error = errorSignal;
result.rmsError = rmsError;
result.maxError = maxError;
result.eventAccepted = eventAccepted;
result.eventRate = mean(eventAccepted);
result.controlUpdateRms = zeros(K, 1);
for k = 1:K
    if k == 1
        previousInput = zeros(1, N);
    else
        previousInput = applied(k - 1, :);
    end
    result.controlUpdateRms(k) = sqrt(mean( ...
        (applied(k, :) - previousInput).^2));
end
targetIteration = find(rmsError <= cfg.targetRmsError, 1, "first");
if isempty(targetIteration)
    result.iterationsToTarget = NaN;
else
    result.iterationsToTarget = targetIteration;
end
result.randomData = randomData;
end
