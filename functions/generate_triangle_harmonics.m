function x = generate_triangle_harmonics(t, f0, numHarmonics)
% GENERATE_TRIANGLE_HARMONICS  Synthesize a symmetric triangular wave
% using its Fourier series (odd harmonics only).
%
%   x = generate_triangle_harmonics(t, f0, numHarmonics)
%
% Inputs:
%   t             - time vector (seconds), e.g. 0:1/fs:duration
%   f0            - fundamental frequency in Hz (e.g. 440)
%   numHarmonics  - number of ODD harmonics to sum.
%                   numHarmonics = 1  -> k = 1            (fundamental only)
%                   numHarmonics = 5  -> k = 1,3,5,7,9
%                   numHarmonics = 50 -> k = 1,3,5,...,99
%
% Output:
%   x - synthesized signal, same size as t
%
% Formula:
%   x(t) = (8/pi^2) * sum_{k odd} [ (-1)^((k-1)/2) / k^2 ] * sin(2*pi*k*f0*t)

    A = 1;                      % amplitude, fixed per spec
    x = zeros(size(t));         % preallocate output

    for i = 1:numHarmonics
        k = 2*i - 1;                          % k-th odd harmonic: 1,3,5,...
        coeff = (-1)^((k-1)/2) / k^2;          % Fourier coefficient
        x = x + coeff * sin(2*pi*k*f0*t);
    end

    x = A * (8 / pi^2) * x;

end
