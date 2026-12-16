function x = normrnd(mu, sigma)
%NORMRND  Octave shim for RW3D_P_SP (Statistics toolbox on MATLAB).
if nargin < 2
    sigma = 1;
end
x = mu + sigma .* randn(size(mu));
end