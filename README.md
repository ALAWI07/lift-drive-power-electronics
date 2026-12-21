# Lift Drive System: Motor, DC Link and Inverter Design (MATLAB/Simulink)

Design and simulation of the electric drive for a high-rise passenger lift (based on the Shard in London). The project goes from the lift's motion profile to the motor, the DC-link capacitor and the inverter switches.

Built for **EENG30013 Power Electronics, Machines & Drive Technologies**, University of Bristol (Year 3, 2026).

---

## Part 1: Lift and motor model

A Simulink model of the full lift: car, counterweight, rope drum, a two-stage gearbox and a permanent-magnet synchronous motor (PMSM).

- Worked out the gear ratios, equivalent inertia and friction seen by the motor.
- Built the speed profile (accelerate, cruise, decelerate) and found the torque, current and voltage the motor needs.
- Used d-q (field-oriented) motor equations with i<sub>d</sub> = 0.
- Checked the results against the speed, acceleration and voltage limits.

**Results:** peak torque 166 N·m, peak current 264 A, peak power about 26.6 kW, and peak voltage 71.5 V, which is below the 81.3 V limit.

![Part 1 lift profile](figures/part1_lift_profile.png)

## Part 2: DC-link capacitor

A Simulink model of the DC link between the rectifier and the inverter. It compares two capacitor options, at nominal capacitance and at 10 % lower capacitance (ageing).

- Measured the voltage ripple, the capacitor RMS current and the ESR loss.
- Split the ripple into the capacitor part and the ESR part.
- Checked each option against the 3 % ripple limit and the current rating.

**Result (option 1, nominal C):** voltage ripple 2.79 % of V<sub>DC</sub> (within the 3 % limit), capacitor current 47.3 A RMS.

![Part 2 DC link ripple](figures/part2_dc_link_ripple.png)

## Part 3: In-depth study. SPWM vs DPWM3, and Si IGBT vs SiC MOSFET

Which inverter switch and modulation scheme gives the lowest total loss at the worst operating point (end of acceleration: full speed and peak torque)?

- Simulated the inverter and used an **FFT** to find the motor harmonic losses.
- Checked the main sidebands **by hand with the Bessel-function formula**. The results agree to within about 1 %.
- Calculated **conduction and switching losses** from the device datasheets.
- Sized the **heatsink** for each case.
- Swept the modulation index to plot the **harmonic distortion factor (HDF)**.

| Case | Total loss |
|---|---|
| Si IGBT + SPWM | 879 W |
| Si IGBT + DPWM3 | 817 W |
| SiC MOSFET + SPWM | 439 W |
| SiC MOSFET + DPWM3 | 417 W |

**Conclusion:** SiC roughly halves the loss. DPWM3 saves a little more, but adds about 3 W of motor loss. The choice of switch matters more than the choice of modulation scheme. Recommended: **SiC MOSFET + DPWM3 with forced-air cooling.**

![Part 3 losses](figures/part3_losses.png)
![Part 3 HDF](figures/part3_hdf.png)

## How to run

Requires MATLAB and Simulink (with Simscape Electrical for Part 3).

- **Part 1:** run `params_P1.m`, then open and run `P1_lift.slx`. `P1_Fig.m` makes the figure.
- **Part 2:** `P2_results.m` runs all 4 cases. `P2_Fig.m` makes the figure. *(Needs `params_P2.m`, which isn't included yet.)*
- **Part 3:** run `params_P3.m`, then `Loss_P3.m`, `Analytic_P3.m` and `Figures_P3.m`. See `README_P3.m` for details.

## Skills shown

MATLAB · Simulink · Simscape · PMSM modelling (d-q frame) · drive-train mechanics · DC-link design · PWM inverters · FFT and harmonic analysis · semiconductor loss and thermal design · Si vs SiC comparison

## Author

**Alawi Ba Alawi**, BEng Electrical and Electronic Engineering, University of Bristol
