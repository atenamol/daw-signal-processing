%% Phase 2 - Sampling, Aliasing & Anti-Aliasing
% Step 1: Record reference voice signal at fs1 = 44100 Hz

clear; clc; close all;

%% Setup
addpath('../functions');

fs1 = 44100;       % reference sampling rate (Hz)
duration = 10;      % recording length (seconds)

%% Record
x_original = record_audio(fs1, duration);

%% Export reference signal
outDir = '../audio_output';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

audiowrite(fullfile(outDir, 'x_original.wav'), x_original, fs1);

disp('Recording complete. Saved as x_original.wav');