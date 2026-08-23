function result = run(method, yd, noise, cfg)
%RUN Execute one nonlinear iterative learning control method.
%   Supported methods are "mfailc", "homfailc", "tb-mfailc",
%   "tb-homfailc", and "asl-pd". The "tb" prefix denotes a
%   test-based candidate acceptance mechanism.

arguments
    method (1,1) string
    yd (1,:) double
    noise (:,:) double
    cfg (1,1) struct
end

method = lower(method);
K = cfg.numIterations;
N = cfg.numTimeSteps;
if numel(yd) ~= N + 1 || ~isequal(size(noise), [K, N])
    error("mfailc:SizeMismatch", ...
        "Expected yd to contain N+1 samples and noise to be K-by-N.");
end

u = zeros(K, N);
y = zeros(K, N + 1);
e = zeros(K, N + 1);
phi = cfg.phiInitial * ones(K, N);
updateAccepted = true(K, 1);
bestRms = inf;

if isempty(cfg.variableTrialLengths)
    trialLengths = N * ones(K, 1);
else
    trialLengths = cfg.variableTrialLengths(:);
    if numel(trialLengths) ~= K || any(trialLengths < 1 | trialLengths > N)
        error("mfailc:InvalidTrialLengths", ...
            "variableTrialLengths must contain K integers in [1,N].");
    end
end

for k = 1:K
    activeN = trialLengths(k);

    if k > 1
        switch method
            case "asl-pd"
                if k > 2
                    kp = 0.1;
                    kd = 0.1;
                    u(k, :) = u(k - 1, :) + 2 * kp * e(k - 1, 2:end) ...
                        + 2 * kd * (e(k - 1, 2:end) - e(k - 2, 2:end));
                end
            otherwise
                phi(k, :) = estimatePhi(method, k, u, y, phi, cfg);
                gain = cfg.learningGain / ...
                    (1 + cfg.learningGainDecay * (k - 1));
                u(k, :) = u(k - 1, :) + gain * cfg.rho .* phi(k, :) ...
                    ./ (cfg.lambda + phi(k, :).^2) .* e(k - 1, 2:end);
        end
    end

    if activeN < N
        u(k, activeN + 1:end) = 0;
    end

    candidateY = mfailc.simulatePlant(u(k, :), noise(k, :));
    candidateE = yd - candidateY;
    candidateE(activeN + 2:end) = 0;
    candidateRms = sqrt(mean(candidateE(1:activeN + 1).^2));

    isTestBased = startsWith(method, "tb-");
    if isTestBased && k > 1 ...
            && candidateRms > bestRms - cfg.testThreshold
        updateAccepted(k) = false;
        u(k, :) = u(k - 1, :);
        y(k, :) = mfailc.simulatePlant(u(k, :), noise(k, :));
        e(k, :) = yd - y(k, :);
        e(k, activeN + 2:end) = 0;
        phi(k, :) = phi(k - 1, :);
    else
        y(k, :) = candidateY;
        e(k, :) = candidateE;
        if isTestBased
            bestRms = min(bestRms, candidateRms);
        end
    end
end

result.method = method;
result.u = u;
result.y = y;
result.e = e;
result.phi = phi;
result.trialLengths = trialLengths;
result.updateAccepted = updateAccepted;
result.rmsError = zeros(K, 1);
result.maxError = zeros(K, 1);
result.controlUpdateRms = zeros(K, 1);
for k = 1:K
    idx = 1:trialLengths(k) + 1;
    result.rmsError(k) = sqrt(mean(e(k, idx).^2));
    result.maxError(k) = max(abs(e(k, idx)));
    if k == 1
        previousInput = zeros(1, N);
    else
        previousInput = u(k - 1, :);
    end
    result.controlUpdateRms(k) = sqrt(mean((u(k, :) - previousInput).^2));
end
result.acceptanceRate = mean(updateAccepted);
targetIteration = find(result.rmsError <= cfg.targetRmsError, 1, "first");
if isempty(targetIteration)
    result.iterationsToTarget = NaN;
else
    result.iterationsToTarget = targetIteration;
end
end

function nextPhi = estimatePhi(method, k, u, y, phi, cfg)
if k == 2
    du = u(k - 1, :);
    dy = y(k - 1, 2:end);
else
    du = u(k - 1, :) - u(k - 2, :);
    dy = y(k - 1, 2:end) - y(k - 2, 2:end);
end

denominator = cfg.mu + du.^2;
isHighOrder = contains(method, "homfailc");
if isHighOrder && k >= 4
    alpha = cfg.highOrderWeights;
    history = alpha(1) * phi(k - 1, :) ...
        + alpha(2) * phi(k - 2, :) + alpha(3) * phi(k - 3, :);
    nextPhi = du .* dy ./ denominator ...
        + cfg.mu * cfg.eta .* history ./ denominator;
else
    nextPhi = phi(k - 1, :) + cfg.eta .* du ./ denominator ...
        .* (dy - phi(k - 1, :) .* du);
end

reset = abs(nextPhi) <= cfg.phiResetThreshold ...
    | sign(nextPhi) ~= sign(cfg.phiInitial);
nextPhi(reset) = cfg.phiInitial;
end
