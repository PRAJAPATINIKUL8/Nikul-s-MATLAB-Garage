# Five-minute demonstration

Nikul Prajapati · MATLAB and Simulink

Start in the extracted repository root. In MATLAB Online, upload and extract the ZIP first. Confirm that `which runGarage` points to this copy. The basic examples use MATLAB. To examine the saved block diagrams, use Simulink as well. The tested release is R2026b.

## How a controller is tested

```mermaid
flowchart TD
    V["Input samples and expected values"] --> F["MATLAB function"]
    V --> W["Simulink model workspace"]
    W --> S["MATLAB Function block"]
    S --> D["Unit Delay when state is needed"]
    D --> S
    F --> C["Compare each output with the expected values"]
    S --> C
    F --> R["Export CSV traces"]
```

[garageCases.m](../garageCases.m) defines sample times, input columns, expected outputs and the output used for feedback. The Simulink builder embeds the source file and test signals. A Unit Delay returns the selected previous value at the next sample. For the fan, that value is the previous on/off command.

## Walkthrough

**First minute — run the checks**

```matlab
r = runGarage(true);
disp(r.samples)
disp([r.motor.energyKJ, r.battery.exactPct(end), r.lane.rmseM])
```

Look for 177 passing controller samples, 107 kJ, 72.5552% and about 0.00644 m. MATLAB opens three figures. Use `runGarage(false)` for the same checks without figures.

**Second minute — count fan starts**

```matlab
commands = r.fanControl;
starts = sum(diff([0 0; commands]) == 1,1)
onSamples = sum(commands,1)
```

The first column is the revised control and the second is the original threshold rule. The start counts are 2 and 4. Compare the time spent on before drawing any conclusion about energy. Inspect the [temperature trace](../results/fan.png).

**Third minute — fail the wheel sensors**

```matlab
w = r.wheelSpeed;
disp(array2table(w,'VariableNames',{'SpeedKph','Valid','Count'}))
disp(sum(w(:,2)))
```

Eleven of the 16 combinations supply at least two valid readings. A valid zero can mean standstill. A zero with a cleared validity flag signals insufficient data. The [CSV](../results/traces/wheelSpeed.csv) includes the four health bits for each row.

**Fourth minute — inspect the model**

```matlab
verifyModels
open_system('automotive/01-fan-control/Garage_fanControl.slx')
```

Allow the verification to finish before opening the fan. Follow the temperature, speed and AC inputs into the controller. Trace the delayed output back to the fourth input. Close the model before rebuilding it.

**Fifth minute — explain the limits**

Use the [lane plot](../results/lane.png) to distinguish the complete kinematic run from the [MPC measurements](../automotive/03-highway-assist/highway/README.md). The kinematic model uses ideal geometry. The MPC subsystem logged lateral error only while active. For a live demonstration, capture the passing command-window output, the fan comparison and the tracking plot together with their units.

## Rebuild or troubleshoot

- Run `folder = buildGarage('fanControl');` for one model or `folder = buildGarage;` for all 12. Each run creates a new directory under `build`. The [MPC rebuild](../automotive/03-highway-assist/highway/rebuildHighway.m) has its own instructions.
- If a model is already loaded, save your work and close that copy. Several original diagrams share names. Avoid adding the entire repository with `genpath`.
- After changing a controller, build and test a fresh SLX before replacing the distributed copy. The verifier detects mismatches between embedded code and adjacent source.
- Without Simulink, run the MATLAB examples and inspect the [CSV data and plots](../results/README.md). For the full highway model, check access to Stateflow and Model Predictive Control Toolbox. The scenario generators have additional dependencies.
- For the original diagrams use `report = auditOriginals;` in a fresh session. The [validation record](validation.md) lists the expected exceptions.

## Questions for a technical interview

1. **Why use a release threshold?** A noisy signal near 90 °C can toggle the fan. Releasing at 85 °C lets it stay on through small fluctuations.
2. **Why store one previous value?** The same temperature can imply different commands depending on whether the fan has already started.
3. **What can both implementations miss?** They share a function and test vectors. A mistaken requirement could be reproduced in both.
4. **Why include uneven time intervals?** Equal endpoints on a uniform grid can make left rectangles and trapezoids agree. An uneven ramp exposes the difference.
5. **How can a small tracking error be misleading?** Error measured only during active control excludes later disengagement. Report the active interval and the speed condition with the error.

[Project index](../README.md) · [From Workspace](https://www.mathworks.com/help/simulink/slref/fromworkspace.html) · [MATLAB Function configuration](https://www.mathworks.com/help/simulink/slref/simulink.matlabfunctionconfiguration.html)
