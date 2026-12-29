# Cruise control and brake cancellation

Nikul Prajapati · Automotive simulations · 04

The controller has three modes. Off is 0, standby is 1 and tracking is 2. An enable signal selects standby. A one-sample set request engages tracking when the target is positive. Braking wins even when set is pressed on the same sample.

[MATLAB function](cruiseControl.m) · [Simulink model](Garage_cruiseControl.slx) · [Input and output data](../../results/traces/cruiseControl.csv)

## What to check

Throttle equals the positive speed deficit in km/h multiplied by 0.08 and limited to 1. The input sequence tests saturation, 5 km/h deficit, overspeed, simultaneous brake and set, release, re-engagement and disable. After a brake request, throttle remains zero until a new set pulse.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.cruiseControl` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/04-cruise-control/Garage_cruiseControl.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 9 samples in MATLAB and Simulink R2026b.

## Original files

[Original Stateflow model](original/CruiseControlLogic.slx) · [Original JMAAB report](original/Cruise_Control_Logic_JMAAB_REPORT.html)

The original chart emits a binary command. The new example introduces proportional demand and an explicit set event. The set input must already be edge-detected. This controller has no automatic braking or vehicle plant.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
