%% FFT and Harmonic Analysis for stator loss calculation
% EENG30013 FFT script to derive the harmonic magnitudes and phase from a waveform
% Input = Structure with time 'VARIABLE'
% Output = harmonic magnitudes and phase
%% UPDATED to fix phase error:
%   - calculating FFT over a single cycle
%   - Using the same interval for voltage and current
%   - Resampling both onto a uniform time grid before performing the FFT

%% Input settings
f_fund = 25;                    % Fundamental frequency [Hz]
max_harmonic = 100;             % Highest harmonic to include in FFT output
t_start = 0.2;                  % Your selected cycle start time

%% Get logged signal
Y_data = sig.signals.values(:); %<---- update with the VARIABLE name used in the structure with time block on Simulink
t_data = sig.time(:); %<---- update with the VARIABLE name used in the structure with time block on Simulink

%% Select one fundamental cycle
T_fund = 1/f_fund;
t_end = t_start + T_fund;

assert(t_start >= t_data(1) && t_end <= t_data(end), ...
    'Selected cycle lies outside the logged data.');

idx = t_data >= t_start - 1e-3 & t_data <= t_end + 1e-3;
t_selected = t_data(idx);
Y_selected = Y_data(idx);

%% Resample onto a uniform grid (endpoint excluded)
samples_per_cycle = 4096;
N = samples_per_cycle;
t = t_start + (0:N-1)'*(T_fund/N);

Y = interp1(t_selected, Y_selected, t, 'linear');

assert(all(isfinite(Y)), ...
    'Resampling failed. Check the selected cycle and logged data.');

%% Remove DC component
Y = Y - mean(Y);

%% FFT
Y_fft = fft(Y)/N;

% Extract positive-frequency harmonics
harmonic_number = (1:max_harmonic)';
harmonic_frequency = harmonic_number*f_fund;

harmonic_amplitude = zeros(max_harmonic,1);
harmonic_rms = zeros(max_harmonic,1);
harmonic_phase_absolute = zeros(max_harmonic,1);

for k = 1:max_harmonic
    bin = k + 1;

    % Peak amplitude and RMS magnitude
    harmonic_amplitude(k) = 2*abs(Y_fft(bin));
    harmonic_rms(k) = harmonic_amplitude(k)/sqrt(2);

    % Absolute phase relative to the start of the selected cycle
    harmonic_phase_absolute(k) = rad2deg(angle(Y_fft(bin)));
end

%% Phase relative to the fundamental
fundamental_phase = harmonic_phase_absolute(1);

harmonic_phase_relative = ...
    harmonic_phase_absolute - harmonic_number*fundamental_phase;

harmonic_phase_relative = ...
    mod(harmonic_phase_relative + 180, 360) - 180;

%% Harmonic table
HarmonicTable = table( ...
    harmonic_number, harmonic_frequency, ...
    harmonic_amplitude, ...
    harmonic_phase_absolute, ...
    'VariableNames', { ...
    'Harmonic', 'Frequency_Hz', ...
    'Amplitude_peak', ...
    'Phase_absolute_deg',});

disp(HarmonicTable);

%% Plot harmonic Peak magnitude
figure;
stem(harmonic_frequency, harmonic_amplitude, 'filled');
xlabel('Frequency (Hz)');
ylabel('Harmonic peak magnitude');
title('Harmonic Magnitudes');
grid on;

%% Plot absolute phase
figure;
stem(harmonic_frequency, harmonic_phase_absolute, 'filled');
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
title('Absolute Harmonic Phase');
grid on;