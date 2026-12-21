%% params_P1.m part 1 parameter set 01
% step 1 numbers from the sheet
% step 2 my hand calcs

%% step 1 numbers from the sheet

%% what the lift has to do
x1_dot = 3.2;     % top speed
t_acc = 3.6;      % speeding up ends
t_dec = 86.4;     % slowing down starts
t_end = 90;       % lift stops
d_tot = 276.48;   % total distance
t_stop = 100;     % sim length
g = 9.81;

%% lift and people
Q_lift = 630;     % empty car
Q_person = 78;
N_person = 10;

%% rope drum
r_drum = 0.22;
J_drum = 7.3;
B_drum = 3.5;

%% gears
% input gear on the motor shaft
J_input = 0.022; B_input = 0.008; M_input = 20;

% input to int gear on the middle shaft
J_in2int = 0.867; B_in2int = 0.425; M_in2int = 70;

% int to output gear also on the middle shaft
J_int2out = 0.12; B_int2out = 0.012; M_int2out = 22;

% output gear on the output shaft
J_output = 0.85; B_output = 0.12; M_output = 66;

%% mains
V_ac = 115;   % rms

%% motor
R_s = 0.012;
L_ds = 0.00015;
L_qs = 0.00015;
lambda_PM = 0.105;   % magnet flux
P = 4;               % pole pairs

J_total = 0.2;       % rotor
B_total = 0.009;

omega_R_rated = 1550;   % rpm
omega_R_max = 1800;     % rpm limit
alpha_R_max = 85;       % accel limit


%% step 2 my hand calcs

%% masses
% counterweight balances the car plus 42% of the load
Q_load = Q_person * N_person;
Q_cwt = Q_lift + 0.42*Q_load;
Q_car = Q_lift + Q_load;
Q_unbal = Q_car - Q_cwt;   % extra weight on the car side
Q_sum = Q_car + Q_cwt;     % everything that moves

%% gear ratios
m_1 = M_in2int / M_input;
m_2 = M_output / M_int2out;
m_total = m_1 * m_2;

%% middle shaft has two gears so add them
J_int = J_in2int + J_int2out;
B_int = B_in2int + B_int2out;

%% dc link
V_DC = sqrt(2) * V_ac;   % peak of the mains
V_lim = 0.5 * V_DC;      % most the motor can get

%% speed
omega_drum = x1_dot / r_drum;
omega_R = m_total * omega_drum;
n_R = omega_R * 60 / (2*pi);   % in rpm to check against the limit
alpha_R = omega_R / t_acc;

%% rope forces
% gravity on the unbalanced mass plus or minus the force to accelerate everything
a_lift = x1_dot / t_acc;
F_acc = Q_unbal*g + Q_sum*a_lift;
F_cruise = Q_unbal*g;
F_dec = Q_unbal*g - Q_sum*a_lift;

%% drum torque
T_drum_acc = F_acc * r_drum;
T_drum_cruise = F_cruise * r_drum;
T_drum_dec = F_dec * r_drum;

%% what the motor sees through the gears
% motor shaft as is, middle shaft / m_1^2, output shaft / m_total^2
J_eq = (J_total + J_input) + J_int/m_1^2 + (J_output + J_drum)/m_total^2;
B_eq = (B_total + B_input) + B_int/m_1^2 + (B_output + B_drum)/m_total^2;

%% journey profile
N = 10;   % steps in each ramp

t_up = linspace(0, t_acc, N+1);
t_down = linspace(t_dec, t_end, N+1);

% tiny 1e-3 gaps make the steps sharp
t_prof = [t_up, t_acc+1e-3, t_dec-1e-3, t_down, t_end+1e-3, t_stop];

w_prof = [alpha_R*t_up, ...
    omega_R, omega_R, ...
    omega_R - alpha_R*(t_down - t_dec), ...
    0, 0];

alpha_prof = [alpha_R*ones(1,N+1), 0, 0, ...
    -alpha_R*ones(1,N+1), 0, 0];

% after the stop the motor still holds the unbalanced load
Tdrum_prof = [T_drum_acc*ones(1,N+1), T_drum_cruise, T_drum_cruise, ...
    T_drum_dec*ones(1,N+1), T_drum_cruise, T_drum_cruise];

%% motor torque = load + accel + friction
T_prof = Tdrum_prof/m_total + J_eq*alpha_prof + B_eq*w_prof;

%% currents
% id = 0 since L_ds = L_qs so it adds no torque
k_T = 1.5 * P * lambda_PM;
iq_prof = T_prof / k_T;
id_prof = 0 * iq_prof;
i_mag = sqrt(id_prof.^2 + iq_prof.^2);

%% voltages
we_prof = P * w_prof;   % electrical speed
vd_prof = R_s*id_prof - we_prof.*L_qs.*iq_prof;
vq_prof = R_s*iq_prof + we_prof.*L_ds.*id_prof + we_prof*lambda_PM;
v_mag = sqrt(vd_prof.^2 + vq_prof.^2);

%% power
P_mech = T_prof .* w_prof;
P_elec = 1.5 * (vd_prof.*id_prof + vq_prof.*iq_prof);

%% for simulink
F_car = -Q_car * g;   % down
F_cwt = -Q_cwt * g;   % down
vd_prof = vd_prof';   % columns for the repeating sequence blocks
vq_prof = vq_prof';

%% quick check against the limits
fprintf('Motor speed  %.1f rpm   (limit %d)\n', n_R, omega_R_max);
fprintf('Accel        %.2f rad/s^2 (limit %d)\n', alpha_R, alpha_R_max);
fprintf('Max |v|      %.1f V     (limit %.1f)\n', max(v_mag), V_lim);
fprintf('Max torque   %.1f N m,  max |i| %.1f A\n', max(T_prof), max(i_mag));