%% Figures_P3 report figures for part 3
close all
set(0, 'DefaultFigureWindowStyle', 'normal')   % undocked, so Position works
load P3_results     % hdf sweep data (fig 1)
Switch_P3           % loss values (fig 2)

%% Figure 1 hdf vs M sim vs as07
AS07_SPWM = [0.013 0.045 0.086 0.129 0.172 0.213 0.253 0.297 0.352 0.427];
AS07_DPWM = [0.048 0.160 0.297 0.427 0.527 0.583 0.592 0.557 0.494 0.425];

figure('Position', [100 100 640 480]); hold on; grid on
plot(M_list, HDF_SPWM, 'k-', 'LineWidth', 1.5)
plot(M_list, HDF_DPWM, 'r-', 'LineWidth', 1.5)
plot(M_list, AS07_SPWM, 'ko', 'MarkerSize', 8)
plot(M_list, AS07_DPWM, 'rs', 'MarkerSize', 8)
xline(0.964, '--', 'OP1', 'LabelOrientation', 'horizontal', 'LabelHorizontalAlignment', 'left', 'FontSize', 14)
xlim([0.05 1.02])
xlabel('Modulation index, M'); ylabel('HDF')
set(gca, 'FontSize', 16)
legend('SPWM (sim)', 'DPWM3 (sim)', 'SPWM (AS07)', 'DPWM3 (AS07)', 'Location', 'northwest', 'FontSize', 13)
exportgraphics(gcf, 'P3_Fig1_HDF.png', 'Resolution', 300)

%% Figure 2 total loss breakdown
cond_IGBT = 6*(P_S_cond + P_D_cond);
cond_SiC = 6*P_M_cond;
L = [cond_IGBT 6*(P_S_on + P_S_off + P_D_rr) P_mot_SPWM;
     cond_IGBT 6*(P_D3_on + P_D3_off + P_D3_rr) P_mot_DPWM3;
     cond_SiC 6*(P_M_on + P_M_off) P_mot_SPWM;
     cond_SiC 6*(P_M3_on + P_M3_off) P_mot_DPWM3];

figure('Position', [100 100 640 480])
bar(L, 'stacked'); ylim([0 1000]); grid on
xticklabels({'IGBT\newlineSPWM','IGBT\newlineDPWM3','SiC\newlineSPWM','SiC\newlineDPWM3'})
xtickangle(0)
set(gca, 'FontSize', 16); xlim([0.5 4.5])
ylabel('Power loss (W)')
legend('Conduction', 'Switching', 'Motor harmonics', 'FontSize', 13)
for r = 1:4
    text(r, sum(L(r,:)) + 10, sprintf('%.0f W', sum(L(r,:))), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 14, 'FontWeight', 'bold')
end
exportgraphics(gcf, 'P3_Fig2_losses.png', 'Resolution', 300)