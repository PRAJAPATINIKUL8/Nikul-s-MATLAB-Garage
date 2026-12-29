# Cooling fan control

Nikul Prajapati · Automotive simulations · 01

A fan controlled by one temperature threshold can cycle repeatedly when its input fluctuates. The original gate requires temperature above 90 °C and either speed below 20 km/h or an air-conditioning request. The revised command uses the same start condition and releases at 85 °C. Losing the speed and AC permission switches the fan off immediately.

[MATLAB function](fanControl.m) · [Simulink model](Garage_fanControl.slx) · [Input and output data](../../results/traces/fanControl.csv)

## What to check

The same 12 samples cause four starts with the original threshold and two with hysteresis. Count rising edges from an initially off state. The fan also stays on for more samples, so this test establishes no energy saving.

![Threshold and hysteresis on the same input](../../results/fan.png)

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.fanControl` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/01-fan-control/Garage_fanControl.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 12 samples in MATLAB and Simulink R2026b.

## Original files

[Original model](original/automotive_fan_control.slx) · [Logic diagram](original/Fan_Control_Logic.pdf) · [Harness input](original/Fan_Control_Logic_Harness_02_HarnessInputs.mat)

The test uses synthetic temperatures. There is no radiator, airflow or engine heat model.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
