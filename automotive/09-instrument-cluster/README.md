# Instrument cluster speed filter

Nikul Prajapati · Automotive simulations · 09

The cluster caps the input at 250 km/h and rejects negative speed by clamping it to zero. A first-order filter moves 25% of the distance from the stored speed to the current reading on each valid sample. The display rounds the result while the feedback path retains its fractional part.

[MATLAB function](clusterSpeed.m) · [Simulink model](Garage_clusterSpeed.slx) · [Input and output data](../../results/traces/clusterSpeed.csv)

## What to check

Two 80 km/h samples raise the filtered speed from 0 to 20 and then 35 km/h. A flagged invalid sample holds the previous speed. A valid 500 km/h sample is limited to 250 before filtering, giving 88.75 km/h internally and 89 on the display. This is a short dropout demonstration. A production display would also need a timeout and fault indication.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.clusterSpeed` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/09-instrument-cluster/Garage_clusterSpeed.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 6 samples in MATLAB and Simulink R2026b.

## Original files

[Dictionary version](original/dictionary/TFT_Cluster_Model.slx) · [Standalone work in progress](original/standalone/TFT_Cluster_Model.slx)

The original standalone model could not update. The new smoothing constant is an explicit design choice. Keep the two original model folders separate on the MATLAB path.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
