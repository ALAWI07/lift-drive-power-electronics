%% P2_figure.m - Part 2 report figure, styled like brief Figure 2-1
CAP = 1; C_scale = 1;              % option 1, nominal C
sim('P2_DClink');                  % fills Iin_sim, VLdc_sim, Ic_sim, Vdc_sim
%% --- Windows ---
wm = [0.15 0.25];                  % measure over 4 fundamental cycles
wp = [0.20 0.225];                 % plot one fundamental cycle
T  = diff(wm);
cut  = @(s,w) getsampleusingtime(s, w(1), w(2));
tavg = @(s) trapz(s.Time, s.Data) / T;
trms = @(s) sqrt(trapz(s.Time, s.Data.^2) / T);
pp   = @(s) max(s.Data) - min(s.Data);
%% --- Measured values ---
iL = cut(Iin_sim, wm);   vL = cut(VLdc_sim, wm);
iC = cut(Ic_sim,  wm);   vC = cut(Vdc_sim,  wm);
IDC = tavg(iL);   dIL = pp(iL);
VLpp = pp(vL);
ICrms = trms(iC);
dVC = pp(vC);
%% --- Ripple split: esr part and pure capacitor part ---
V_ESR = ESR * interp1(iC.Time, iC.Data, vC.Time);
V_Cap = vC.Data - V_ESR;
dVESR = max(V_ESR) - min(V_ESR);
dVCap = max(V_Cap) - min(V_Cap);
%% --- Data to plot ---
D = {cut(Iin_sim,wp), cut(VLdc_sim,wp), cut(Ic_sim,wp), cut(Vdc_sim,wp)};
ylab = {'I_{LDC} (A)', 'V_{LDC} (V)', 'I_C (A)', 'V_C (V)'};
%% --- Figure layout: 4 stacked panels, labels left, notes right ---
close all;
figure('Color','w','Position',[100 100 900 850]);
L = 0.20; W = 0.52; H = 0.19; G = 0.02; B = 0.08;   % left, width, height, gap, bottom
ax = gobjects(1,4);
for k = 1:4
    ax(k) = axes('Position', [L, B + (4-k)*(H+G), W, H]);
    plot(ax(k), D{k}.Time, D{k}.Data, 'k', 'LineWidth', 0.6);
    grid(ax(k), 'on'); box(ax(k), 'on');
    xlim(ax(k), wp); set(ax(k), 'FontSize', 9);
    ylabel(ax(k), ylab{k}, 'Rotation', 0, 'FontSize', 11, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
    ax(k).YLabel.Units = 'normalized';
    ax(k).YLabel.Position = [-0.12 0.5 0];
    if k < 4
        set(ax(k), 'XTickLabel', []);   % time ticks only on the bottom panel
    end
    disableDefaultInteractivity(ax(k));
end
ylim(ax(3), [-65 65]);
xlabel(ax(4), 't (s)', 'FontSize', 11);
%% --- Arrows and notes on the right ---
fy = @(a,y) a.Position(2) + (y - a.YLim(1)) / diff(a.YLim) * a.Position(4);  % data y -> figure y
xa = L + W + 0.04;                      % x position of the arrows
note = @(y,str) annotation('textbox', [xa+0.03, y-0.06, 0.24, 0.12], 'String', str, ...
    'EdgeColor', 'none', 'VerticalAlignment', 'middle', 'FontSize', 10, 'Interpreter', 'tex');
% panel 1: double arrow across the ripple
y1 = fy(ax(1), min(D{1}.Data));  y2 = fy(ax(1), max(D{1}.Data));
annotation('doublearrow', [xa xa], [y1 y2]);
note((y1+y2)/2, sprintf('%.2f%% of I_{DC}', 100*dIL/IDC));
% panel 2: arrow pointing at the plot
ym = ax(2).Position(2) + ax(2).Position(4)/2;
annotation('arrow', [xa+0.02 xa-0.03], [ym ym]);
note(ym, sprintf('V_{LDC} = %.2f V_{p-p}', VLpp));
% panel 3: arrow pointing at the plot
ym = ax(3).Position(2) + ax(3).Position(4)/2;
annotation('arrow', [xa+0.02 xa-0.03], [ym ym]);
note(ym, sprintf('I_{C,RMS} = %.1f A_{rms}', ICrms));
% panel 4: double arrow across the ripple, total plus the two parts
y1 = fy(ax(4), min(D{4}.Data));  y2 = fy(ax(4), max(D{4}.Data));
annotation('doublearrow', [xa xa], [y1 y2]);
note((y1+y2)/2, {sprintf('%.2f%% of V_{DC} (%.2f V_{p-p})', 100*dVC/Vdc, dVC), ...
    sprintf('V_C = %.2f V_{p-p}', dVCap), ...
    sprintf('V_{ESR} = %.2f V_{p-p}', dVESR)});
%% --- Export ---
exportgraphics(gcf, 'P2_figure.png', 'Resolution', 300);
fprintf('IDC %.2f A, dIL %.2f A | VLDC %.2f V | IC,RMS %.2f A | dVC %.2f V (%.2f %%)\n', ...
    IDC, dIL, VLpp, ICrms, dVC, 100*dVC/Vdc);
fprintf('Ripple split: V_C %.2f V p-p, V_ESR %.2f V p-p\n', dVCap, dVESR);