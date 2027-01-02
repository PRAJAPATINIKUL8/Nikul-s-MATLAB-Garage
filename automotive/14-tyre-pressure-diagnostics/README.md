# Tyre pressure diagnostics

Nikul Prajapati  
M.Sc. Electrical Engineering and Information Technology (Automation), in progress · TH Deggendorf

Can a pressure drop distinguish a slow leak from cold weather? On a sealed tyre, the raw detector raised two false leak alarms. Correcting absolute pressure to 20 °C removed both. During a simulated leak, warming initially hid the pressure loss from the raw detector.

![Cold spells on the sealed tyre and detection times on the leaking tyre](comparison.png)

## Run in MATLAB

Set this folder as the current folder. The [main function](tyrePressureDiagnostics.m) uses base MATLAB. The [separate regression test](testTyrePressureDiagnostics.m) reads [reference.csv](reference.csv) and runs independently of the 12 Simulink models.

```matlab
[metrics,runs] = tyrePressureDiagnostics();       % plots and writes tyreMetrics.csv
[metrics,runs] = tyrePressureDiagnostics(false);  % no graphics or file writes
testTyrePressureDiagnostics
```

The two cells in `runs` contain the sealed and leaking tyre histories. The [72-hour replay](replay.gif) shows when each alarm changes state.

## Model and alarm logic

Both cases start at 331.325 kPa absolute and 20 °C. Gas temperature falls to −8 °C and −14 °C in two cold spells, then rises from 20 °C at hour 48 to 34 °C at hour 60 before cooling again. In the leak case, pressure at the reference temperature falls by 1 kPa/h starting at hour 48.

At five-minute intervals both detectors receive the same synthetic pressure readings. The model adds repeatable sensor errors of up to 0.4 kPa and 0.25 °C plus one −16 kPa pressure error at hour 22. The raw detector subtracts measured pressure from the initial reference. The second uses the fixed-volume [ideal gas law](https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/equation-of-state-ideal-gas-2/) to correct the reading first.

`corrected kPa = absolute kPa × 293.15 / (measured °C + 273.15)`

Both detectors require three consecutive losses of at least 12 kPa and clear at 8 kPa or less. These illustrative thresholds reject the isolated error.

## Independent Python results

| Detector | False alarms on sealed tyre | Time in false alarm | Delay from leak onset |
| --- | ---: | ---: | ---: |
| Raw | 2 | 22 h 30 min | 18 h 45 min |
| Compensated | 0 | 0 min | 12 h 20 min |

False events count new alarms before the leak or at any time on the sealed tyre. Delay measures time to the first new alarm from leak onset. The CSV uses NaN when no onset or detection exists. With a 0.2 kPa/h leak, the compensated detector missed the leak within the 24 hours available.

Python generated the [chart](comparison.png), replay and reference CSV. A gas-amount calculation and two independent alarm implementations agreed on the default event times. Checks covered noiseless compensation, the isolated error, hysteresis and a below-threshold leak. Both MATLAB files passed static syntax checks. Native execution, plotting, CSV export and the MATLAB test remain unverified.

This simulation assumes fixed volume and a representative gas temperature. It estimates air loss. A sealed tyre can still have low pressure in cold weather. See [NHTSA tyre guidance](https://www.nhtsa.gov/vehicle-safety/tires) for real pressure warnings.

AI assisted with the MATLAB code, independent numerical checks, figures and documentation.
