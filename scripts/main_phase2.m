%% Phase 2 - Sampling, Aliasing & Anti-Aliasing
% Loads the voice recording captured by main_phase2_record.m and
% performs naive vs. principled downsampling.

clear; clc; close all;

%% Setup
addpath('../functions');

outDir = '../audio_output';
fs1 = 44100;  % original sampling rate

%% Load existing recording
pkg load signal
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