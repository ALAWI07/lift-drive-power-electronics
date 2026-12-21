%% switch_p3 igbt + diode losses (spwm op1)

%% 1. operating point
% op1 from motor model and dc link from as05
I_hat = 143.8; mi = 0.964; cos_theta = 0.914;
f_sw = 8e3; V_DC = 325;

%% 2. igbt data (transistor 1)
% on state is v0 + r*i from fig 3
% switching energy is E = A + B*I from fig 13 at 400v
V0_S = 1.23; r_S = 0.0117;
A_on = -1.7e-3; B_on = 0.096e-3;
A_off = -0.77e-3; B_off = 0.031e-3;
V_test = 400;

%% 3. diode data (diode 4)
% same v0 + r*i model and qrr for recovery loss
V0_D = 0.72; r_D = 0.0071;
Q_rr = 4.16e-6; V_R = 400;

%% 4. conduction losses (week 7)
% igbt gets +MC and diode gets -MC since high pf means igbt conducts more
MC = mi*cos_theta;
P_S_cond = r_S*I_hat^2*(1/8 + MC/(3*pi)) + V0_S*I_hat*(1/(2*pi) + MC/8);
P_D_cond = r_D*I_hat^2*(1/8 - MC/(3*pi)) + V0_D*I_hat*(1/(2*pi) - MC/8);

%% 5. switching losses (week 7)
% energy per switch times f_sw scaled from 400v down to our dc link
P_S_on  = f_sw*(V_DC/V_test)*(A_on/2 + B_on*I_hat/pi);
P_S_off = f_sw*(V_DC/V_test)*(A_off/2 + B_off*I_hat/pi);
E_rr = 0.5*Q_rr*V_R;
P_D_rr = f_sw*(V_DC/V_R)*E_rr/2;

%% 6. totals and print
P_leg_cond = 2*(P_S_cond + P_D_cond);
fprintf('P_S,cond = %.1f W | P_D,cond = %.1f W | P_leg,cond = %.1f W\n', P_S_cond, P_D_cond, P_leg_cond);
fprintf('P_S,on = %.1f W | P_S,off = %.1f W | P_D,rr = %.1f W\n', P_S_on, P_S_off, P_D_rr);

%% 7. dpwm3 skipped switching
% leg is clamped 60 of 180 deg so only 2/3 of the switching loss is left
P_D3_on  = P_S_on*2/3;
P_D3_off = P_S_off*2/3;
P_D3_rr  = P_D_rr*2/3;
fprintf('DPWM3: P_S,on = %.1f W | P_S,off = %.1f W | P_D,rr = %.1f W\n', P_D3_on, P_D3_off, P_D3_rr);

%% 8. totals inverter + motor
% 6 igbts and 6 diodes plus motor loss per phase from loss_p3
P_inv_SPWM  = 6*(P_S_cond + P_S_on + P_S_off + P_D_cond + P_D_rr);
P_inv_DPWM3 = 6*(P_S_cond + P_D3_on + P_D3_off + P_D_cond + P_D3_rr);
P_mot_SPWM  = 3*7.79;
P_mot_DPWM3 = 3*8.70;
fprintf('SPWM : inverter %.0f W + motor %.1f W = %.0f W\n', P_inv_SPWM, P_mot_SPWM, P_inv_SPWM+P_mot_SPWM);
fprintf('DPWM3: inverter %.0f W + motor %.1f W = %.0f W\n', P_inv_DPWM3, P_mot_DPWM3, P_inv_DPWM3+P_mot_DPWM3);

%% 9. sic mosfet 3 (imw65r007m2h)
% mosfet conducts both ways so no seperate diode loss
R_DS = 11e-3;
P_M_cond = R_DS*I_hat^2/4;

% only one datasheet point so assume energy goes up with current
I_test_M = 146.3;
B_on_M  = 3.607e-3/I_test_M;
B_off_M = 2.511e-3/I_test_M;
P_M_on  = f_sw*(V_DC/V_test)*(B_on_M*I_hat/pi);
P_M_off = f_sw*(V_DC/V_test)*(B_off_M*I_hat/pi);
P_M3_on  = P_M_on*2/3;
P_M3_off = P_M_off*2/3;

P_invM_SPWM  = 6*(P_M_cond + P_M_on + P_M_off);
P_invM_DPWM3 = 6*(P_M_cond + P_M3_on + P_M3_off);
fprintf('MOSFET: P_M,cond = %.1f W | P_M,on = %.1f W | P_M,off = %.1f W\n', P_M_cond, P_M_on, P_M_off);
fprintf('MOSFET SPWM : inverter %.0f W + motor %.1f W = %.0f W\n', P_invM_SPWM, P_mot_SPWM, P_invM_SPWM+P_mot_SPWM);
fprintf('MOSFET DPWM3: inverter %.0f W + motor %.1f W = %.0f W\n', P_invM_DPWM3, P_mot_DPWM3, P_invM_DPWM3+P_mot_DPWM3);

%% 10. thermal max heatsink r_sa (week 7)
%  spwm losses used since its the worst case for heat
T_j_max = 150; T_a = 40;
P_S_tot = P_S_cond + P_S_on + P_S_off;
P_M_tot = P_M_cond + P_M_on + P_M_off;
Rsa_S = (T_j_max - T_a)/P_S_tot - (0.17 + 0.21);
Rsa_M = (T_j_max - T_a)/P_M_tot - (0.24 + 0.21);
fprintf('Max R_sa: IGBT %.2f C/W, MOSFET %.2f C/W\n', Rsa_S, Rsa_M);