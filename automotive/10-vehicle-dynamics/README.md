# Vehicle motion on a level road

Nikul Prajapati · Automotive simulations · 10

The plant obeys `m dv/dt = F − b v`. The original examples use 1000 kg mass, 40 N·s/m drag and 400 N drive. The function integrates the linear equation exactly over one second with constant force, starting from the previous speed.

[MATLAB function](vehicleStep.m) · [Simulink model](Garage_vehicleStep.slx) · [Input and output data](../../results/traces/vehicleStep.csv)

## What to check

The analytical terminal speed is 10 m/s and the time constant is 25 s. Starting at rest, the car reaches 6.321 m/s after 25 powered steps. It then coasts for 25 more steps. The CSV time is the **beginning** of each force interval and SpeedMps is the updated speed at its end. The test compares each row with the exponential solution.

## Run

From the repository root, `r = runGarage(false);` checks the MATLAB cases. Inspect `r.vehicleStep` for this example. The [test vectors](../../garageCases.m) define the input order, sample time and expected outputs.

```matlab
open_system('automotive/10-vehicle-dynamics/Garage_vehicleStep.slx')
```

The model stores its test inputs internally. Run it in Simulink or use `verifyModels` from the root to check the 12 controller test benches. This example passed 50 samples in MATLAB and Simulink R2026b.

## Original files

[Force balance](original/force/PRACTICAL_ASSIGNMENT_02.slx) · [Alternate exercise](original/force/que_02.slx) · [Flat surface](original/flat/FlatSurface.slx) · [Drag and dictionary examples](original/drag)

The drag law is linear. Grade, aerodynamic drag proportional to speed squared and drivetrain losses are omitted.

[Project index](../../README.md) · [Testing and limitations](../../docs/validation.md)
