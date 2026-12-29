# Simulation results

Nikul Prajapati · MATLAB Online R2026b · 29 December 2026

[Controller and study data](traces) · [MATLAB export function](../exportGarageResults.m) · [Figure source](plot_results.py)

The 12 controller CSV files contain one row per sample. Read the input columns first, followed by the calculated outputs in [test-vector order](../garageCases.m). Time is in seconds. Feedback uses the previous sample and starts at zero.

| Experiment | Data | Figure |
| --- | --- | --- |
| Cooling fan | [Temperature, speed, AC and both commands](traces/fanControl.csv) | [Start count](fan.png) |
| Kinematic lane change | [Path, heading, steering and error](traces/laneChange.csv) | [Lateral tracking](lane.png) |
| Highway MPC | [Active lateral error and relative yaw](traces/highwayMPC.csv) | [Model and run notes](../automotive/03-highway-assist/highway/README.md) |
| Battery | [Exact charge and four numerical estimates](traces/batterySOC.csv) | [Absolute errors](battery.png) |
| Motor | [Power and cumulative energy](traces/motorEnergy.csv) | [Load cycle](energy.png) |

## Reproduce the data

Run `folder = exportGarageResults;` at the repository root in MATLAB. It writes 15 CSV files under a new `build` directory. They include the 12 controller traces and the motor, battery and kinematic studies. These are MATLAB function outputs. The saved Simulink benches were checked separately against the same expected samples.

The sixteenth CSV comes from the full MPC simulation. To reproduce it, start in `automotive/03-highway-assist`.

```matlab
out = sim('Garage_HighwayMPC');
x = out.cross_track;
a = out.Theta_e;
assert(isequal(x.Time,a.Time))
T = table(x.Time,x.Data(:),a.Data(:),'VariableNames', ...
    {'time_s','lateral_deviation_m','relative_yaw_rad'});
writetable(T,fullfile(tempdir,'highwayMPC.csv'))
```

The published MPC trace uses 12 significant digits. Repeated solver timestamps are retained. The other CSV files use MATLAB's table export precision. Tiny solver errors computed before export can differ in the last digits from errors recalculated using the CSV.

## Redraw the figures

Run `python results/plot_results.py` from the repository root. This reads the committed traces and replaces the four PNG files in this directory. The figures were rendered with Python 3.12.16, NumPy 2.3.5 and Matplotlib 3.10.8. The MATLAB tests do not require Python.
