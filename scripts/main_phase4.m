%% Phase 4 - 3-Band Equalizer & Z-Plane Analysis
% Step 1: Design three 4th-order Butterworth filters (bass, mid, treble)

clear; clc; close all;
pkg load signal  % for freqz and butter functions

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