%% Analytic_P3.m - hand check of sideband losses (AS07 Task 3)
% Week 5 Bessel formula for the main PWM sidebands at OP1,
% compared with the simulation (Loss_P3) and the AS07 answers.
% Run Loss_P3 first (SPWM, mi = 0.964) so Pn_R exists.

params_P3;           % Vdc, R_Load, L_Load, R_p from one place
mi = 0.964;           % OP1 modulation index (AS06 / AS07 Task 3)

%       m   n    f [Hz]
SB = [  1   2    300;     % fc + 2f1
    1  -2    200;     % fc - 2f1
    2   1    525;     % 2fc + f1
    2  -1    475 ];   % 2fc - f1

m = SB(:,1);  n = SB(:,2);  f = SB(:,3);

q = m + n/R_p;                                          % [zzz
V = 2*Vdc ./ (pi*q) .* abs(besselj(n, q*pi*mi/2));       % [V] peak
I = V ./ (2*pi*f*L_Load);                               % [A] peak
P = I.^2 * R_Load / 2;                                  % [W] /2 because peak

P_sim  = Pn_R([12 8 21 19]);          % [W] sim I²R at 300, 200, 525, 475 Hz
P_sim  = P_sim(:);                    % make it a column
P_AS07 = [2.69; 3.71; 0.21; 0.65];    % [W] AS07 Task 3 answers

T = table(f, q, V, I, P, P_sim, P_AS07, ...
    'VariableNames', {'f_Hz','q','V_pk','I_pk','P_W','P_sim_W','P_AS07_W'});
disp(T)
fprintf('Total sideband loss: analytical = %.2f W, sim = %.2f W, AS07 = %.2f W\n', ...
    sum(P), sum(P_sim), sum(P_AS07));