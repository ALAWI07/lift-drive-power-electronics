%% Loss_P3.m harmonic stator loss per phase at op1 (as07 task 2)
mi = 0.964;   % op1
sim('P3_model');

% fft of voltage then current
sig = Va; FFT_P3; close all
V_rms = harmonic_rms; V_ph = harmonic_phase_absolute;
sig = Ia; FFT_P3; close all
I_rms = harmonic_rms; I_ph = harmonic_phase_absolute;

% way 1 using v*i*cos of the angle between them for each harmonic
phi = V_ph - I_ph;
Pn = V_rms .* I_rms .* cosd(phi);
P_harm = sum(Pn(2:end));   % skip n = 1 since thats the fundamental

% way 2 using i^2*r as a check
Pn_R = I_rms.^2 * R_Load;
P_harm_R = sum(Pn_R(2:end));

fprintf('Harmonic loss per phase: V·I·cos = %.2f W,  I²R = %.2f W\n', P_harm, P_harm_R);