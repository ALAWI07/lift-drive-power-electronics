%% Sweep_P3.m HDF vs M for one modulation scheme (AS07 Task 1)
V1_M1  = 161.95;               % [V] fundamental at M = 1 (fixed for all M)
M_list = 0.1:0.1:1;            % M = 0.1, 0.2, ... 1.0
HDF    = zeros(size(M_list));  % results

for j = 1:numel(M_list)
    mi = M_list(j);            % set M for this run
    sim('P3_model');           % run the model
    sig = Va;
    FFT_P3; close all          % harmonics, close the 2 figures
    Vn = harmonic_amplitude(2:end);
    n  = harmonic_number(2:end);
    HDF(j) = 18 * (R_p * sqrt(sum((Vn./n).^2)) / V1_M1 / pi)^2;
    fprintf('M = %.1f  HDF = %.3f\n', mi, HDF(j));
end