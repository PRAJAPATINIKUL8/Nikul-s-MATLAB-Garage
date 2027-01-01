# Regenerative brake blending

Nikul Prajapati  
M.Sc. Electrical Engineering and Information Technology (Automation), in progress · TH Deggendorf

What happens when the battery fills partway through a stop? In this simulation, a 60 kWh pack starting at 99.85% can store another 90 Wh. It fills at 13.85 s. The friction brakes then supply all remaining braking power.

![Energy recovery and friction demand in the final stop](comparison.png)

## Run in MATLAB

Set this folder as the current folder. The [main function](regenerativeBraking.m) uses base MATLAB. The [regression test](testRegenerativeBraking.m) also needs [reference.csv](reference.csv). It runs separately from the original 12 Simulink models.

```matlab
[metrics,runs] = regenerativeBraking();       % plots and writes brakingMetrics.csv
[metrics,runs] = regenerativeBraking(false);  % no graphics or file writes
testRegenerativeBraking
```

Each cell of `runs` corresponds to one metrics row. Power is averaged over each 50 ms interval. Charge and stored energy are sampled at its end. The [near-full replay](replay.gif) separates battery storage, conversion loss and friction.

## Braking model

A 1,800 kg vehicle slows from 30 to 22 m/s in 4 s, then to 12 m/s in 3 s and finally to rest in 6 s. Two 2 s constant-speed intervals separate the events. All four runs use this synthetic speed trace.

The friction-only baseline dissipates the entire kinetic energy drop. The blended controller takes as much regenerative power as the motor and battery allow. Its 3,400 N force limit fades linearly to zero below 4 m/s. The battery stores 82% of generator input, capped at 36 kW and the remaining space. Friction supplies the difference at the wheels.

## Independent Python results

| Initial charge | Braking | Stored (Wh) | Conversion loss (Wh) | Friction (Wh) | Peak friction (kW) |
| --- | --- | ---: | ---: | ---: | ---: |
| 60% or 99.85% | Friction only | 0 | 0 | 225.00 | 131.50 |
| 60% | Blended | 96.75 | 21.24 | 107.01 | 87.60 |
| 99.85% | Blended | 90.00 | 19.76 | 115.24 | 87.60 |

Each row accounts for 225 Wh. The two blended runs have the same peak friction power because the hardest braking occurs before the battery fills. Starting near full adds 8.23 Wh of friction work during the final stop.

Python generated the [chart](comparison.png), replay and reference CSV. A force-times-distance calculation agreed with stepwise kinetic energy differences. Reducing the step to 5 ms changed recovered energy by less than 0.001 Wh. Full battery, disabled charging, speed holds, power limits and energy balance passed independently. Both MATLAB files passed static syntax checks. Native execution, plotting, CSV export and the MATLAB test remain unverified.

This educational model assumes a level road, fixed efficiency and an abrupt battery cutoff. It omits drag, rolling resistance, tyre slip, charge taper and actuator delays. The prescribed speed trace cannot establish stopping performance. See [MathWorks on regenerative and friction braking](https://uk.mathworks.com/help/sdl/ug/regenerative-friction-braking-control.html) for background.

AI assisted with the model, MATLAB source, independent calculations, tests, figures and documentation.
