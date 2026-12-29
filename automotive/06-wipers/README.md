# Wiper timing and rain bands

Nikul Prajapati · Automotive simulations · 06

The command-driven model uses a 100 ms tick. Commands 0, 1, 2 and 3 select off, intermittent, low and high. Intermittent operation gives ten ticks at 50 followed by thirty ticks at zero. Low and high use the original dictionary values 50 and 100. Service overrides the command and resets the timer.

[MATLAB function](wiperControl.m) · [Simulink model](Garage_wiperControl.slx) · [Input and output data](../../results/traces/wiperControl.csv)

## What to check

The 47 samples check the full cycle, re-entry after service, both continuous commands, off and an unknown command. The third function input is the previous tick, initially zero.

The separate [rain-density function](rainWiper.m) and [rain model](Garage_rainWiper.slx) preserve the older chart's three bands. Values below 40 give 100, values from 40 to below 80 give 200 and values from 80 give 500. These are model units. That chart has no dry state. [Six boundary samples](../../results/traces/rainWiper.csv)

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.wiperControl` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/06-wipers/Garage_wiperControl.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 47 samples in MATLAB and Simulink R2026b.

## Original files

[Command chart](original/command/wipercontrol.slx) · [Corrected enumeration](original/command/WiperModes.m) · [Rain chart](original/rain/State_Flow_Wiper_Model.slx)

The enum class now loads, but the original command chart still has inconsistent symbols and unresolved dimensions. Use the two tested replacements above. The timing example omits park sensing and motor dynamics.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
