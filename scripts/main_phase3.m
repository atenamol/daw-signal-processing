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

% Normalize the voice too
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
decayRate = 0.5;  % higher = faster decay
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

%% FIR Echo (impulse response view)
alpha_fir = 0.6;
R = round(0.4 * fs);  % delay in samples (0.4s at this fs)
numRepeats = 5;       % i = 0,1,2,3,4

% Build h[n] = sum_{i=0}^{4} alpha^i * delta[n - iR]
h_len = (numRepeats - 1) * R + 1;
h = zeros(h_len, 1);
for i = 0:(numRepeats - 1)
    h(i*R + 1) = alpha_fir^i;   % +1 for 1-indexing
end

% Plot the impulse response
figure;
stem(0:h_len-1, h);
xlabel('n (samples)'); ylabel('h[n]');
title('FIR Echo Impulse Response (\alpha = 0.6, 5 repeats)');
grid on;
saveas(gcf, '../plots/phase3_fir_impulse_response.png');

% Apply via direct convolution
y_fir_stable = conv(x_studio, h);

% Normalize to avoid clipping
y_fir_stable = y_fir_stable / max(abs(y_fir_stable));

audiowrite(fullfile(outDir, 'y_fir_stable.wav'), y_fir_stable, fs);

disp('FIR echo complete. Saved as y_fir_stable.wav');

%% IIR Echo (feedback difference equation): y[n] = x[n] + alpha*y[n-R]
% Implemented as a filter with b = [1] (numerator) and a feedback
% coefficient at lag R in the denominator: a = [1, 0, ..., 0, -alpha]
% so that filter(b, a, x) realizes y[n] - alpha*y[n-R] = x[n].

alpha_stable = 0.6;
a_stable = zeros(1, R + 1);
a_stable(1) = 1;
a_stable(R + 1) = -alpha_stable;
b_iir = 1;

y_iir_stable = filter(b_iir, a_stable, x_studio);
y_iir_stable = y_iir_stable / max(abs(y_iir_stable));

audiowrite(fullfile(outDir, 'y_iir_stable.wav'), y_iir_stable, fs);

disp('IIR echo (stable, alpha=0.6) complete. Saved as y_iir_stable.wav');

%% IIR Echo - unstable case (alpha = 1.05)
alpha_unstable = 1.05;
a_unstable = zeros(1, R + 1);
a_unstable(1) = 1;
a_unstable(R + 1) = -alpha_unstable;

y_iir_unstable = filter(b_iir, a_unstable, x_studio);

% NOTE: we do NOT normalize this the same way -- an unstable system's
% amplitude grows without bound, so normalizing just rescales the
% blow-up rather than showing it. We clip/limit instead so audiowrite
% doesn't error, but the growth pattern itself should be visible in the
% waveform plot before this clipping is applied.
y_iir_unstable_raw = y_iir_unstable;  % keep raw version for plotting
y_iir_unstable = max(min(y_iir_unstable, 1), -1);  % hard clip for export

audiowrite(fullfile(outDir, 'y_iir_unstable.wav'), y_iir_unstable, fs);

disp('IIR echo (unstable, alpha=1.05) complete. Saved as y_iir_unstable.wav');

%% Stability comparison plot (2-panel subplot)
figure;
subplot(2,1,1);
plot(y_iir_stable);
title('IIR Echo - Stable (\alpha = 0.60)');
xlabel('n (samples)'); ylabel('Amplitude');

subplot(2,1,2);
plot(y_iir_unstable_raw);
title('IIR Echo - Unstable (\alpha = 1.05)');
xlabel('n (samples)'); ylabel('Amplitude');

saveas(gcf, '../plots/phase3_iir_stability_comparison.png');