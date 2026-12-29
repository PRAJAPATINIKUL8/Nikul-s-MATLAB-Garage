# Engine speed limits

Nikul Prajapati · Automotive simulations · 00

The requirement is a bounded speed calculation. The raw speed is `100x − 50y + 400`. The output is limited to 100–3000 rpm. The original model does not define physical units for x and y.

[MATLAB function](engineSpeed.m) · [Simulink model](Garage_engineSpeed.slx) · [Input and output data](../../results/traces/engineSpeed.csv)

## What to check

At (10, 5) both outputs are 1150 rpm. At (40, 0) the output is 3000 rpm and the raw request is 4400 rpm. The tests include both exact limits and requests beyond them.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.engineSpeed` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/00-engine-speed/Garage_engineSpeed.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 5 samples in MATLAB and Simulink R2026b.

## Original files

[Requirements version](original/requirements/Engine_Speed_Control.slx) · [Requirement set](original/requirements/Engine_Speed_Control.slreqx) · [Advisor version](original/advisor/Engine_Speed_Control.slx)

Open one version at a time. Both use the same model name. The requirements files stay with their linked version. This is a static calculation, with no engine dynamics.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
