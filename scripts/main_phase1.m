%% Phase 1 - Additive Synthesis: Triangle Wave via Fourier Series
% Synthesizes three versions of a 440 Hz triangular wave using
% increasing numbers of odd harmonics.

clear; clc; close all;

%% Setup
addpath('../functions');   % adjust if running from a different working dir

fs = 44100;         % sampling rate (Hz)
f0 = 440;            % fundamental frequency (Hz) - musical note A4
duration = 2;         % signal length (seconds)
t = 0:1/fs:duration;  % time vector

%% Synthesize the three cases
x_a = generate_triangle_harmonics(t, f0, 1);    % (a) 1st harmonic only
x_b = generate_triangle_harmonics(t, f0, 5);    % (b) k = 1,3,5,7,9
x_c = generate_triangle_harmonics(t, f0, 50);   % (c) 50 harmonics

%% Quick sanity check (temporary - not part of deliverables yet)
disp('Signals synthesized:');
disp(['x_a length: ', num2str(length(x_a))]);
disp(['x_b length: ', num2str(length(x_b))]);
disp(['x_c length: ', num2str(length(x_c))]);

%% Export to .wav
% Normalize to avoid clipping, since audiowrite expects values in [-1, 1]
x_a_norm = x_a / max(abs(x_a));
x_b_norm = x_b / max(abs(x_b));
x_c_norm = x_c / max(abs(x_c));

outDir = '../audio_output';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

audiowrite(fullfile(outDir, 'x_a.wav'), x_a_norm, fs);
audiowrite(fullfile(outDir, 'x_b.wav'), x_b_norm, fs);
audiowrite(fullfile(outDir, 'x_c.wav'), x_c_norm, fs);

disp('Exported x_a.wav, x_b.wav, x_c.wav to audio_output/');

%% Time-domain comparison (subplot)
% Zoom into a short window so individual cycles are visible
% (full-length plot would look solid due to ~440 cycles/sec)
t_zoom_end = 0.01;  % 10 ms -> about 4-5 periods at 440 Hz
zoomIdx = t <= t_zoom_end;

figure;
subplot(3,1,1);
plot(t(zoomIdx), x_a(zoomIdx));
title('Case (a): 1st Harmonic Only');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,1,2);
plot(t(zoomIdx), x_b(zoomIdx));
title('Case (b): Harmonics k = 1,3,5,7,9');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,1,3);
plot(t(zoomIdx), x_c(zoomIdx));
title('Case (c): 50 Harmonics');
xlabel('Time (s)'); ylabel('Amplitude');

saveas(gcf, '../plots/phase1_time_domain_comparison.png');

% As harmonics increase, the waveform sharpens from a pure sine (a)
% toward the characteristic pointed peaks and linear ramps of a true
% triangle wave (c), consistent with Fourier series convergence.

%% Frequency-domain verification (50-harmonic case)
N = length(x_c);
X = fft(x_c);
X_shifted = fftshift(X);
f_axis = (-N/2:N/2-1) * (fs/N);   % frequency axis centered at 0

figure;
plot(f_axis, abs(X_shifted));
xlim([-5000 5000]);  % zoom near the fundamental and low harmonics
title('Magnitude Spectrum |X(f)| - Case (c), 50 Harmonics');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');
grid on;
saveas(gcf, '../plots/phase1_fft_spectrum.png');

% Expected peaks at odd multiples of f0: 440, 1320, 2200, 3080, 3960 Hz, etc.
% (and their negative-frequency mirrors), consistent with the Fourier
% series containing only odd harmonics.