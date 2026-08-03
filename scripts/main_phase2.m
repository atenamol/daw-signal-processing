%% Phase 2 - Sampling, Aliasing & Anti-Aliasing
% Loads the voice recording captured by main_phase2_record.m and
% performs naive vs. principled downsampling.

clear; clc; close all;
pkg load signal

%% Setup
addpath('../functions');

outDir = '../audio_output';
fs1 = 44100;  % original sampling rate

%% Load existing recording
[x_original, fs_check] = audioread(fullfile(outDir, 'x_original.wav'));

if fs_check ~= fs1
    warning('Loaded file sample rate (%d) does not match expected fs1 (%d)', fs_check, fs1);
end

disp('Loaded existing x_original.wav');

%% Naive decimation (no anti-aliasing filter)
fs2 = 8000;  % target sampling rate (Hz)

decimationFactor = fs1 / fs2;  % 44100/8000 = 5.5125 -- not an integer!

% Since fs1/fs2 isn't a whole number, we can't use simple index-dropping
% (e.g. x(1:N:end)) directly. Instead, resample the time axis by picking
% the nearest original sample for each new time step -- this still
% performs naive/unfiltered downsampling, just handling the non-integer
% ratio correctly.
t_original = (0:length(x_original)-1) / fs1;
t_naive = 0:1/fs2:t_original(end);

x_naive = interp1(t_original, x_original, t_naive, 'nearest');

audiowrite(fullfile(outDir, 'x_naive.wav'), x_naive, fs2);

disp('Naive decimation complete. Saved as x_naive.wav');

%% Principled decimation (with anti-aliasing filter)
cutoff = 3800;               % anti-aliasing cutoff frequency (Hz)
filterOrder = 4;             % Butterworth filter order
nyquist_original = fs1 / 2;  % Nyquist for the ORIGINAL sampling rate

% Design a low-pass Butterworth filter, normalized cutoff (0 to 1,
% where 1 = Nyquist frequency of fs1)
Wn = cutoff / nyquist_original;
[b, a] = butter(filterOrder, Wn, 'low');

% Apply the filter to the original (44100 Hz) signal BEFORE downsampling
x_filtered = filter(b, a, x_original);

% Now downsample the filtered signal using the same nearest-neighbor
% approach as the naive case, so the only difference between x_naive
% and x_antialiased is the filtering step -- not the resampling method
x_antialiased = interp1(t_original, x_filtered, t_naive, 'nearest');

audiowrite(fullfile(outDir, 'x_antialiased.wav'), x_antialiased, fs2);

disp('Anti-aliased decimation complete. Saved as x_antialiased.wav');

%% Frequency-domain comparison (subplot)
% Original signal: full [-8000, 8000] Hz view
N1 = length(x_original);
X1 = fftshift(fft(x_original));
f1 = (-N1/2:N1/2-1) * (fs1/N1);

% Naive and antialiased: [-4000, 4000] Hz view (their own Nyquist range)
N2 = length(x_naive);
X2 = fftshift(fft(x_naive));
f2 = (-N2/2:N2/2-1) * (fs2/N2);

N3 = length(x_antialiased);
X3 = fftshift(fft(x_antialiased));
f3 = (-N3/2:N3/2-1) * (fs2/N3);

figure;
subplot(3,1,1);
plot(f1, abs(X1));
xlim([-8000 8000]);
title('Original Signal (44100 Hz)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');

subplot(3,1,2);
plot(f2, abs(X2));
xlim([-4000 4000]);
title('Naive Decimation (8000 Hz, no filter)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');

subplot(3,1,3);
plot(f3, abs(X3));
xlim([-4000 4000]);
title('Anti-Aliased Decimation (8000 Hz, filtered)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');

% Expect: the naive spectrum shows folded/mirrored energy near the edges
% of [-4000, 4000] Hz (content that was above 3800 Hz "wrapping" back in),
% while the anti-aliased spectrum stays cleaner near those edges since
% the Butterworth filter removed that content before downsampling.

saveas(gcf, '../plots/phase2_spectral_comparison.png');

%% Overlay comparison: naive vs anti-aliased (clearer view of aliasing)
figure;
plot(f2, abs(X2), 'r'); hold on;
plot(f3, abs(X3), 'b');
xlim([-4000 4000]);
legend('Naive', 'Anti-aliased');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');
title('Naive vs Anti-Aliased Spectrum Overlay');
grid on;

saveas(gcf, '../plots/phase2_naive_vs_antialiased_overlay.png');
% The red (naive) curve sits above the blue (anti-aliased) curve across
% most of the spectrum, especially in the noise floor and near the
% +-4000 Hz edges. This gap is the aliasing artifact: high-frequency
% content above 3800 Hz in the original recording had nowhere to go but
% fold back into this range during naive decimation. The anti-aliasing
% filter removed that content beforehand, so the blue curve stays lower.
% The main voice peaks match closely between both, as expected, since
% they sit well below the 3800 Hz cutoff and aren't affected by the filter.