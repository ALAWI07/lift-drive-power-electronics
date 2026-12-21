%% P1_figure.m - Part 1 report figure, styled like Figure 1-3
params_P1;
close all;                                    % start with a fresh window
figure('Color','w','Position',[100 100 1000 950]);
%% 1. Machine Angular Velocity
ax1 = subplot(4,1,1);
plot(t_prof, w_prof, 'LineWidth', 1.5); grid on; hold on
ylim([0 180]);
ylabel('\omega_R [rad/s]'); title('Machine Angular Velocity');
%% 2. Machine Electromagnetic Torque
ax2 = subplot(4,1,2);
plot(t_prof, T_prof, 'LineWidth', 1.5); grid on; hold on
ylim([0 200]);
ylabel('Torque [Nm]'); title('Machine Electromagnetic Torque');
%% 3. Machine Currents
ax3 = subplot(4,1,3);
h3 = plot(t_prof, id_prof, t_prof, iq_prof, 'LineWidth', 1.5); grid on; hold on
h3(3) = plot(t_prof, i_mag, '--', 'LineWidth', 1.5);
ylim([-50 300]);
ylabel('Current [A]'); title('Machine Currents');
%% 4. Machine Voltages
ax4 = subplot(4,1,4);
h4 = plot(t_prof, vd_prof, t_prof, vq_prof, 'LineWidth', 1.5); grid on; hold on
h4(3) = plot(t_prof, v_mag, '--', 'LineWidth', 1.5);
h4(4) = yline(V_lim, 'k:', 'LineWidth', 1.2);
ylim([-40 115]);
ylabel('Voltage [V]'); xlabel('Time [s]'); title('Machine Voltages');
%% Lock the axes (no accidental zoom/pan) and force 0-90 s
for ax = [ax1 ax2 ax3 ax4]
    xlim(ax, [0 90]);
    disableDefaultInteractivity(ax);
end
%% Legends - one row in the top right of each plot
lg3 = legend(ax3, h3, {'I_{sd}', 'I_{sq}', 'I_{mag}'}, ...
             'Location', 'northeast', 'NumColumns', 3, 'AutoUpdate', 'off');
lg4 = legend(ax4, h4, {'V_{sd}', 'V_{sq}', 'V_{mag}', sprintf('V_{lim} = %.1f V', V_lim)}, ...
             'Location', 'northeast', 'NumColumns', 4, 'AutoUpdate', 'off');
%% Peaks (all at the end of acceleration, t = 3.6 s)
[w_pk, kw] = max(w_prof);
[T_pk, kT] = max(T_prof);
[P_pk, kP] = max(P_mech);
[I_pk, kI] = max(i_mag);
[V_pk, kV] = max(v_mag);
%% Callouts (text + arrow to the peak), like Figure 1-3
drawnow;   % fix the axes positions first
callout(ax1, t_prof(kw), w_pk, 12, 120, ...
    sprintf('Max Angular Velocity = %.1f rad/s (%.0f rpm), \\alpha = %.1f rad/s^2', w_pk, n_R, alpha_R));
callout(ax2, t_prof(kT), T_pk, 12, 175, ...
    sprintf('Max Electro-magnetic Torque = %.1f Nm', T_pk));
callout(ax2, t_prof(kP), T_prof(kP), 12, 135, ...
    sprintf('Max Mechanical Power = %.1f kW', P_pk/1000));
callout(ax3, t_prof(kI), I_pk, 12, 240, ...
    sprintf('Max current magnitude = %.1f A, Electrical Power = %.1f kW', I_pk, P_elec(kI)/1000));
callout(ax4, t_prof(kV), V_pk, 12, 30, ...
    sprintf('Max Voltage Magnitude = %.1f V, Electrical Power = %.1f kW', V_pk, P_elec(kV)/1000));
%% Export for the report
exportgraphics(gcf, 'P1_figure.png', 'Resolution', 300);
%% ---------- helper: arrow from text (xt,yt) to point (xp,yp) ----------
function callout(ax, xp, yp, xt, yt, str)
    p  = ax.Position;  xl = ax.XLim;  yl = ax.YLim;
    nx = @(x) p(1) + (x - xl(1)) / diff(xl) * p(3);   % data -> figure units
    ny = @(y) p(2) + (y - yl(1)) / diff(yl) * p(4);
    annotation('arrow', [nx(xt) nx(xp)], [ny(yt) ny(yp)], ...
               'HeadLength', 6, 'HeadWidth', 6);
    text(ax, xt + 0.5, yt, str, 'FontSize', 9);
end