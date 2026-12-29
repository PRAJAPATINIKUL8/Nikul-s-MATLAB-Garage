# Vehicle speed from wheel sensors

Nikul Prajapati · Automotive simulations · 07

The estimator uses four wheel speeds in km/h and four health flags. Each reading must be enabled, finite and nonnegative. At least two valid readings are required for an arithmetic mean. A separate validity flag distinguishes a stopped vehicle from insufficient evidence.

[MATLAB function](wheelSpeed.m) · [Simulink model](Garage_wheelSpeed.slx) · [Input and output data](../../results/traces/wheelSpeed.csv)

## What to check

The test applies all 16 health masks to 30, 36, 42 and 48 km/h in front-left, front-right, rear-left and rear-right order. Eleven masks produce a valid estimate. The four single-sensor cases and the all-failed case return zero with validity cleared. The MATLAB tests also cover NaN, infinity, a negative reading and valid standstill.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.wheelSpeed` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/07-wheel-speed/Garage_wheelSpeed.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 16 samples in MATLAB and Simulink R2026b.

## Original files

[Original ABS speed chart](original/ABS_VehicleSpeed_Model.slx)

This exercise estimates speed. It does not detect slip, reject plausible biased sensors or actuate brakes.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
