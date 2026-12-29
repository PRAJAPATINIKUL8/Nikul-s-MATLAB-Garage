# Seat-belt warning

Nikul Prajapati · Automotive simulations · 02

A warning requires an occupied seat, an open buckle and speed strictly above the test threshold. The original comparator had an unconnected input. The new function accepts the threshold explicitly in km/h.

[MATLAB function](seatBeltWarning.m) · [Simulink model](Garage_seatBeltWarning.slx) · [Input and output data](../../results/traces/seatBeltWarning.csv)

## What to check

The five samples use a 10 km/h example threshold. The warning is off at 10 and on at 11 for an occupied, unbuckled seat. Buckling the belt clears it. This example does not model chime timing or regulatory requirements.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.seatBeltWarning` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/02-seat-belt/Garage_seatBeltWarning.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 5 samples in MATLAB and Simulink R2026b.

## Original files

[Display version](original/Seatblet_warning_system.slx) · [Gauge version](original/Seatblet_warning_system_1.slx)

Both original files retain their historical spelling. The gauge version also lacks a wired speed input.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
