%% Phase 4 - 3-Band Equalizer & Z-Plane Analysis
% Step 1: Design three 4th-order Butterworth filters (bass, mid, treble)

clear; clc; close all;
pkg load signal

%% Setup
addpath('../functions');

outDir = '../audio_output';
plotsDir = '../plots';

%% Load Phase 3 FIR echo output (input to the equalizer)
[x_in, fs] = audioread(fullfile(outDir, 'y_fir_stable.wav'));
x_in = x_in(:);

disp('Loaded y_fir_stable.wav as input to the equalizer');

%% Filter design parameters
filterOrder = 4;
nyquist = fs / 2;

bassCutoff = 300;              % low-pass cutoff (Hz)
midRange   = [300, 2000];      % band-pass range (Hz)
trebleCutoff = 2000;           % high-pass cutoff (Hz)

%% Design the three Butterworth filters
[b_bass, a_bass]     = butter(filterOrder, bassCutoff / nyquist, 'low');
[b_mid, a_mid]       = butter(filterOrder, midRange / nyquist, 'bandpass');
[b_treble, a_treble] = butter(filterOrder, trebleCutoff / nyquist, 'high');

disp('Designed bass (low-pass), mid (band-pass), and treble (high-pass) filters');

%% Sanity check: frequency response of all three filters
[H_bass, f_bass]     = freqz(b_bass, a_bass, 1024, fs);
[H_mid, f_mid]       = freqz(b_mid, a_mid, 1024, fs);
[H_treble, f_treble] = freqz(b_treble, a_treble, 1024, fs);

figure;
plot(f_bass, abs(H_bass), 'b'); hold on;
plot(f_mid, abs(H_mid), 'g');
plot(f_treble, abs(H_treble), 'r');
xlim([0 5000]);
legend('Bass (low-pass)', 'Mid (band-pass)', 'Treble (high-pass)');
xlabel('Frequency (Hz)'); ylabel('|H(f)|');
title('3-Band Equalizer: Filter Frequency Responses');
grid on;
saveas(gcf, fullfile(plotsDir, 'phase4_filter_freqz.png'));

%% Apply filters in parallel to the Phase 3 signal
y_bass   = filter(b_bass, a_bass, x_in);
y_mid    = filter(b_mid, a_mid, x_in);
y_treble = filter(b_treble, a_treble, x_in);

disp('Applied all three filters to y_fir_stable.wav');

%% Mix with gains - Bass Boost configuration
G_bass_boost   = 2.5;
G_mid_boost    = 1.0;
G_treble_boost = 0.5;

y_bass_boost = (G_bass_boost * y_bass) + (G_mid_boost * y_mid) + (G_treble_boost * y_treble);
y_bass_boost = y_bass_boost / max(abs(y_bass_boost));  % normalize to avoid clipping

audiowrite(fullfile(outDir, 'y_bass_boost.wav'), y_bass_boost, fs);
disp('Bass Boost mix complete. Saved as y_bass_boost.wav');

%% Mix with gains - Muffled configuration
G_bass_muffled   = 2.0;
G_mid_muffled    = 0.1;
G_treble_muffled = 0.1;

y_muffled = (G_bass_muffled * y_bass) + (G_mid_muffled * y_mid) + (G_treble_muffled * y_treble);
y_muffled = y_muffled / max(abs(y_muffled));  % normalize to avoid clipping

audiowrite(fullfile(outDir, 'y_muffled.wav'), y_muffled, fs);
disp('Muffled mix complete. Saved as y_muffled.wav');

%% Z-plane analysis: pole-zero plots for all three filters
figure('Position', [100, 100, 1000, 400]);  % wider figure so subplots aren't cramped
 
subplot(1,3,1);
zplane(b_bass, a_bass);
title('Bass (Low-pass)');
 
subplot(1,3,2);
zplane(b_mid, a_mid);
title('Mid (Band-pass)');
 
subplot(1,3,3);
zplane(b_treble, a_treble);
title('Treble (High-pass)');
 
print(fullfile(plotsDir, 'phase4_zplane.png'), '-dpng', '-r300');

%% Impulse response (impz) for all three filters
[h_bass_imp, n_bass]     = impz(b_bass, a_bass);
[h_mid_imp, n_mid]       = impz(b_mid, a_mid);
[h_treble_imp, n_treble] = impz(b_treble, a_treble);
 
figure;
plot(n_bass, h_bass_imp, 'b'); hold on;
plot(n_mid, h_mid_imp, 'g');
plot(n_treble, h_treble_imp, 'r');
legend('Bass', 'Mid', 'Treble');
xlabel('n (samples)'); ylabel('h[n]');
title('Impulse Responses of the 3-Band Equalizer Filters');
grid on;
xlim([0 150]);  % zoom into the active decay region
 
print(fullfile(plotsDir, 'phase4_impz.png'), '-dpng', '-r300');
 
disp('Impulse responses plotted. All three should decay toward zero, confirming stability.');
 
%% FFT comparison: Bass Boost vs Muffled
N_bb = length(y_bass_boost);
X_bb = fftshift(fft(y_bass_boost));
f_bb = (-N_bb/2:N_bb/2-1) * (fs/N_bb);
 
N_mf = length(y_muffled);
X_mf = fftshift(fft(y_muffled));
f_mf = (-N_mf/2:N_mf/2-1) * (fs/N_mf);
 
figure;
subplot(2,1,1);
plot(f_bb, abs(X_bb));
xlim([-5000 5000]);
title('Bass Boost - |X(f)|');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');
 
subplot(2,1,2);
plot(f_mf, abs(X_mf));
xlim([-5000 5000]);
title('Muffled - |X(f)|');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');
 
print(fullfile(plotsDir, 'phase4_fft_bassboost_vs_muffled.png'), '-dpng', '-r300');
 
disp('FFT comparison complete. Muffled should show noticeably less high-frequency content than Bass Boost.');