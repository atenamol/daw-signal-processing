%% Phase 3 - Dynamic Echo & Convolution
% Step 1: Studio Mix -- combine Phase 1's richest signal (50 harmonics)
% with Phase 2's clean voice recording.

clear; clc; close all;

%% Setup
addpath('../functions');

outDir = '../audio_output';
f0 = 440;

%% Load the clean voice signal (Phase 2 reference recording)
[x_voice, fs] = audioread(fullfile(outDir, 'x_original.wav'));
x_voice = x_voice(:);  % ensure column vector

% Normalize the voice
x_voice = x_voice / max(abs(x_voice));

disp('Loaded and normalized clean voice signal (x_original.wav)');

%% Regenerate the Phase 1 music signal, matched to voice rate & duration
t = (0:length(x_voice)-1)' / fs;
x_music = generate_triangle_harmonics(t, f0, 50);
x_music = x_music / max(abs(x_music));  % normalize before shaping

disp('Regenerated 50-harmonic music signal at matching rate/duration');

%% Apply exponential damping to the music
% Decays the music over time so it doesn't overpower the voice and feels
% like a natural backing track rather than a static drone.
decayRate = 0.5; 
envelope = exp(-decayRate * t);
x_music_damped = x_music .* envelope;

%% Mix: keep voice clearly dominant over the damped music
musicGain = 0.25;
voiceGain = 1.0;

x_studio = voiceGain * x_voice + musicGain * x_music_damped;

% Normalize the final mix to avoid clipping
x_studio = x_studio / max(abs(x_studio));

audiowrite(fullfile(outDir, 'x_studio.wav'), x_studio, fs);

disp('Studio mix complete. Saved as x_studio.wav');