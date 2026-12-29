# Highway assistance

Nikul Prajapati · Automotive simulations · 03

The steering block combines a curvature feedforward term with feedback on lateral and heading errors. Angles are in radians, position in metres and curvature in inverse metres. The steering limit is ±0.5 rad. Positive error means vehicle minus reference.

[MATLAB function](laneSteering.m) · [Simulink model](Garage_laneSteering.slx) · [Input and output data](../../results/traces/laneSteering.csv)

## What to check

The six isolated samples check straight travel, feedback signs, curvature and both limits. [laneChange.m](laneChange.m) closes the loop with a kinematic bicycle at 20 m/s. Its 2.33 m wheelbase follows a 3.6 m quintic shift between x = 25 m and x = 125 m.

The 10 s simulation uses a 0.05 s step. RMS lateral offset at matched x is 6.44 mm, versus 2.719 m for continued straight driving. Peak offset is 12.93 mm. This ideal geometry excludes tyre slip, actuator delays and sensing noise. The numbers describe this particular simulation.

![Position and lateral offset](../../results/lane.png)

[Full trajectory](../../results/traces/laneChange.csv) · [Original MPC model and repair notes](highway/README.md)

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.laneSteering` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/03-highway-assist/Garage_laneSteering.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 6 samples in MATLAB and Simulink R2026b.

## Full highway model

[Repaired MPC simulation](Garage_HighwayMPC.slx) · [Builder and test](highway/rebuildHighway.m)

## Original files

[Original 2021a controller](highway/Highway_Assist.slx) · [Two empty 2025a diagrams and their dictionaries](original)

The original controller includes longitudinal and lateral control. The smaller steering example above allows the feedback law to be studied independently.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
