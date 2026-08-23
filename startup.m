function startup()
%STARTUP Add this repository to the MATLAB path.

projectRoot = fileparts(mfilename("fullpath"));
addpath(projectRoot);
fprintf("MFAILC-Simulations added to the MATLAB path.\n");
end
