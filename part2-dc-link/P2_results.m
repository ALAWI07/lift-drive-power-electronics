%% P2_results.m run both capacitors at nominal and 10% low C and print the checks
% keep the scope closed while this runs (4 runs about a minute each)

cases = [1 1; 2 1; 1 0.9; 2 0.9];   % CAP and C_scale for each run
w = [0.15 0.25];                    % steady state window

res = zeros(size(cases,1), 6);
Irate_n = zeros(size(cases,1), 1);

for n = 1:size(cases,1)
    CAP = cases(n,1); C_scale = cases(n,2);
    % InitFcn runs params_P2 with these values and the model saves Vdc_sim and Ic_sim
    sim('P2_DClink');

    v = getsampleusingtime(Vdc_sim, w(1), w(2));
    ic = getsampleusingtime(Ic_sim, w(1), w(2));

    % trapz so uneven solver steps dont skew the rms
    Vpp = max(v.Data) - min(v.Data);
    IcR = sqrt(trapz(ic.Time, ic.Data.^2) / diff(w));

    res(n,:) = [CAP, C_scale, Vpp, 100*Vpp/Vdc, IcR, IcR^2*ESR];
    Irate_n(n) = Irate;
end

fprintf('\nCap  C_scale  Vdc p-p (V)  ripple %%  IcRMS (A)  rating (A)  used %%  ESR loss (W)\n');
for n = 1:size(res,1)
    fprintf('%3d  %7.2f  %11.2f  %8.2f  %9.2f  %10d  %6.0f  %12.0f\n', ...
        res(n,1), res(n,2), res(n,3), res(n,4), res(n,5), Irate_n(n), ...
        100*res(n,5)/Irate_n(n), res(n,6));
end
fprintf('Limits: ripple %.2f V (3 %%), eq 3 IcRMS %.1f A\n', dVripple, iCRMS);

% back to the defaults (option 2 nominal C)
clear CAP C_scale
params_P2;