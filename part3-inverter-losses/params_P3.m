% Part 3 parameters Values: AS07 Table 1

Vdc = 325;        % DC link voltage (V)
f1 = 25;          % fundamental frequency (Hz)
if ~exist('mi','var'), mi = 0.964; end   % modulation index (default 1, sweep sets it)
if ~exist('R_p','var'), R_p = 10; end    % pulse ratio (default 10, can override)
Fsw = R_p*f1;     % switching freq = 250 Hz
if ~exist('Ts','var'), Ts = 500e-9; end   % [s] sample time (default, can override)
Td = 0;           % dead time (s)
R_Load = 0.054;   % load resistance (ohm)
L_Load = 2.85e-3; % load inductance (H)
