# Voltage-qualified display logic

Nikul Prajapati · Automotive simulations · 05

The historical display subsystem leaves the output independent of the requested mode. The replacement explicitly checks enable and the 30–50 V inclusive range before decoding the request.

[MATLAB function](displayLogic.m) · [Simulink model](Garage_displayLogic.slx) · [Input and output data](../../results/traces/displayLogic.csv)

## What to check

| Request | Output code | Meaning |
| --- | --- | --- |
| 0 | 2 | Off |
| 1 | 1 | On |
| 2 | 3 | Standby |
| Other, disabled or out of range | 0 | Blank |

The limits and output codes come from the dictionary. Request encoding is a design choice for this example. Tests cover each valid mode, both boundaries, below and above range, disable and an unknown request.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.displayLogic` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/05-display-logic/Garage_displayLogic.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 7 samples in MATLAB and Simulink R2026b.

## Original files

[TJA display model](original/TJA_Model.slx) · [Data dictionary](original/TJA_Data.sldd) · [Modeling exercises](../../modeling/guidelines/README.md)

The archived display logic contains unconnected inputs. The revised output is a display state only.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
