# Lift Drive System Design

Individual project for the BEng Electrical & Electronic Engineering course at the University of Bristol (EENG30013 Power Electronics, Machines & Drive Technologies).
The project designs and simulates the electric drive for a high-rise lift (the Shard) in MATLAB and Simulink.

## Overview
- **Part 1, Lift and motor:** modelled the car, counterweight, gearbox and PMSM motor. Peak torque 166 N·m, peak power 26.6 kW, voltage within the limit.
- **Part 2, DC link:** compared two capacitor options. Voltage ripple 2.79 %, within the 3 % limit.
- **Part 3, Inverter losses:** compared SPWM vs DPWM3, and a Si IGBT vs a SiC MOSFET. SiC cut the total loss from 879 W to 439 W. DPWM3 saved a little more.

![Lift profile](figures/part1_lift_profile.png)
![Inverter losses](figures/part3_losses.png)

## My Role
- Built the Simulink models and wrote all the MATLAB scripts.
- Did the motor, capacitor, harmonic (FFT) and switching-loss calculations, and checked them by hand.
- Sized the heatsink and recommended SiC + DPWM3 with forced-air cooling.

**Tools:** MATLAB, Simulink, Simscape Electrical, FFT, PMSM d-q model, PWM inverters
