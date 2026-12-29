# Interior light control

Nikul Prajapati · Automotive simulations · 08

The two lighting requirements select the input that controls the LED. In automatic mode any open door turns the light on. In manual mode the switch controls the light. The inactive input has no effect.

[MATLAB function](interiorLight.m) · [Simulink model](Garage_interiorLight.slx) · [Input and output data](../../results/traces/interiorLight.csv)

## What to check

All eight combinations of mode, door and switch are tested. With automatic mode selected, opening the door turns the LED on even when the manual switch is off. Switching to manual with the same door and switch inputs turns it off.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.interiorLight` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/08-interior-light/Garage_interiorLight.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 8 samples in MATLAB and Simulink R2026b.

## Original files

[Lighting requirements](original/requirements/Interior_Light_Control.slreqx) · [Unwired requirements diagram](original/requirements/Interior_Light_Control.slx) · [Switch-driven version](original/switches/untitled.slx)

The original requirements diagram has disconnected ports and a chart parse error. The two requirements are implemented directly in the new function. Fading and door debounce are outside this model.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
