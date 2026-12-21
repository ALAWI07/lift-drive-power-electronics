%% PART 3 README
% These files work out the harmonic losses, inverter losses and heatsink
% size at op1 (mi = 0.964).
%
% This file is comments only. Running it does nothing.

%% HOW TO RUN IT
% 1. run params_P3 first
% 2. then Loss_P3
% 3. then Analytic_P3
% 4. then Figures_P3
%
% Figures_P3 runs Switch_P3 by itself, so you don't need to run that one.
% Simscape shows some "equation locations" warnings when the model runs,
% but they are just warnings and the results are fine.

%% WHAT EACH FILE DOES
% params_P3     - sets the dc link, load and pulse ratio.
% P3_model      - the Simulink inverter model.
% FFT_P3        - does the FFT.
% Loss_P3       - runs the model and gets the harmonic loss per phase.
% Analytic_P3   - checks the 4 main sidebands by hand with the Bessel formula.
% Switch_P3     - does the IGBT, diode and SiC MOSFET losses and the heatsink.
% Figures_P3    - makes the two report figures.
% P3_results.mat - has the HDF sweep data for Fig 1.
% Sweep_P3      - runs the HDF sweep over M and saves P3_results.mat.
%                 You don't need to run it, the .mat file is already saved.

%% RESULTS
% Harmonic loss per phase is 7.79 W using I^2*R (6.00 W using V*I*cos).
% The hand check of the sidebands gives 7.24 W, against 7.32 W from the
% sim and 7.26 W from AS07, so they all agree.
%
% Total loss with the IGBT is 879 W for SPWM and 817 W for DPWM3.
% With the SiC MOSFET it drops to 439 W for SPWM and 417 W for DPWM3.
% So SiC roughly halves the loss, and DPWM3 saves a bit more on top.
%
% Max heatsink R_sa is 0.46 C/W for the IGBT and 1.14 C/W for the MOSFET.
% This uses the SPWM losses, since that's the worst case for heat.

%% FIGURES
% P3_Fig1_HDF.png    - HDF vs M, with sim and AS07 on the same plot.
% P3_Fig2_losses.png - stacked bar of all the losses for the 4 cases.

%% ASSUMPTIONS
% - Hot datasheet curves are used (150 C IGBT, 175 C diode and MOSFET).
% - Switching energy is scaled from 400 V down to 325 V.
% - DPWM3 only switches 2/3 of the time, so its switching loss is 2/3 of SPWM.
% - The MOSFET conducts both ways, so there is no separate diode loss.