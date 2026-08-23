function y = simulatePlant(u, disturbance)
%SIMULATEPLANT Simulate the piecewise nonlinear plant for one trial.

N = numel(u);
if numel(disturbance) ~= N
    error("mfailc:SizeMismatch", ...
        "The input and disturbance must have the same length.");
end

y = zeros(1, N + 1);
for t = 1:N
    if t <= 50
        y(t + 1) = y(t) / (1 + y(t)^2) + u(t)^3 ...
            + disturbance(t);
    else
        numerator = y(t) * y(t - 1) * y(t - 2) * u(t - 1) ...
            * (y(t - 2) - 1) + (1 + round(t / 50)) * u(t);
        denominator = 1 + y(t - 1)^2 + y(t - 2)^2;
        y(t + 1) = numerator / denominator + disturbance(t);
    end
end
end
