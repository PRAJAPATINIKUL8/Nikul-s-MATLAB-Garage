# Traction motor thermal derating

Nikul Prajapati  
M.Sc. Electrical Engineering and Information Technology (Automation), in progress · TH Deggendorf

How much torque does a motor give up when winding temperature limits a climb? On the hotter of two simulated climbs, derating lowered the peak by 41.10 °C. The motor delivered 41.66 N·m less than requested on average. On the standard climb, both policies delivered the full request.

![Winding temperatures and delivered torque on both climbs](comparison.png)

## Run in MATLAB

Set this folder as the current folder. The [main function](motorThermalDerating.m) runs with base MATLAB. The [separate regression test](testMotorThermalDerating.m) reads [reference.csv](reference.csv) and runs independently of the 12 Simulink models.

```matlab
[metrics,runs] = motorThermalDerating();       % plots and writes metrics.csv
[metrics,runs] = motorThermalDerating(false);  % no graphics or file writes
testMotorThermalDerating
```

Each cell of `runs` holds the time history for the corresponding row of `metrics`. The [stress climb replay](stress.gif) shows the first torque reduction near the one-minute mark.

## Model and inputs

Each 600 s climb uses a constant shaft torque request as a proxy for hill load. Both policies start from the same winding and housing temperature on each climb.

| Climb | Request | Initial motor | Coolant |
| --- | ---: | ---: | ---: |
| Standard | 180 N·m | 65 °C | 45 °C |
| Stress | 240 N·m | 95 °C | 65 °C |

Copper loss in watts is `0.055 × torque² × (1 + 0.00393 × (winding °C − 20))` using delivered torque in N·m. Heat flows from winding to housing and then to a constant-temperature coolant. Another 400 W enters the housing. The [source](motorThermalDerating.m) lists heat capacities and conductances.

The fixed policy always supplies the request. The second policy supplies full torque through 125 °C, then reduces the fraction linearly to zero at 160 °C. These are illustrative settings. Forward Euler updates both temperatures every 0.25 s.

## Independent Python results

| Climb | Policy | Peak winding (°C) | Mean unmet (N·m) | Peak unmet (N·m) |
| --- | --- | ---: | ---: | ---: |
| Standard | Fixed | 98.31 | 0 | 0 |
| Standard | Derated | 98.31 | 0 | 0 |
| Stress | Fixed | 173.54 | 0 | 0 |
| Stress | Derated | 132.44 | 41.66 | 51.00 |

Unmet torque equals request minus delivery. The mean covers all 2,400 command intervals, including full delivery. The CSV also gives the time integral in N·m·s. On the stress climb the first reduction occurred at 64 s.

Python generated the [chart](comparison.png), replay and reference values. The Euler traces agreed with SciPy DOP853 within 0.03 °C for winding temperature across the four runs. Torque bounds, heat balance, zero demand and hot starts passed in Python. Both MATLAB files passed static syntax checks. MATLAB execution, plotting, CSV export and native regression remain unverified.

The model omits vehicle speed feedback, coolant dynamics and sensor delays. It cannot predict whether a vehicle will maintain speed. Parameters and loads are synthetic. [MathWorks’ PMSM thermal example](https://www.mathworks.com/help/simscape-electrical/ug/pmsm-with-thermal-model.html) provides background on temperature-dependent motors.

AI assisted with the model, MATLAB source, independent calculations, tests, figures and documentation.
