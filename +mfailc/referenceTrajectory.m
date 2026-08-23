function yd = referenceTrajectory(numTimeSteps)
%REFERENCETRAJECTORY Build the piecewise reference used in the thesis code.

arguments
    numTimeSteps (1,1) double {mustBeInteger,mustBePositive} = 100
end

yd = zeros(1, numTimeSteps + 1);
for t = 1:numTimeSteps
    if t <= 30
        yd(t + 1) = 0.5 * (-1)^round(t / 10);
    elseif t <= 70
        yd(t + 1) = 0.5 * sin(t * pi / 10) ...
            + 0.3 * cos(t * pi / 10);
    else
        yd(t + 1) = 0.5 * (-1)^round(t / 10);
    end
end
end
