# Quarter-car suspension

Nikul Prajapati  
M.Sc. Electrical Engineering and Information Technology (Automation), in progress · TH Deggendorf

How much suspension travel does a smoother ride cost? On a 50 mm bump, the bounded semi-active damper reduced simulated body acceleration RMS by 38.6% and used 4.70 mm more peak travel.

![Fixed and semi-active acceleration and travel on both roads](comparison.png)

## Run in MATLAB

Set this folder as the current folder. The [main function](quarterCar.m) needs only base MATLAB. The [regression test](testQuarterCar.m) also needs [reference.csv](reference.csv). Both run separately from the original 12 Simulink models.

```matlab
[metrics,runs] = quarterCar();       % plots and writes metrics.csv
[metrics,runs] = quarterCar(false);  % no graphics or files
testQuarterCar
```

Each cell of `runs` contains the time history for the corresponding row of `metrics`. The [slow-motion replay](bump.gif) shows when the largest compression occurs relative to the bump.

## Model and inputs

The 300 kg body and 40 kg wheel start at rest about static equilibrium. An 18 kN/m suspension spring and damper connect them. A 190 kN/m tyre spring connects the wheel to the road. These are illustrative parameters.

The fixed damper uses 1,500 N·s/m. The semi-active law approximates a skyhook force proportional to body velocity. It limits damping to 500–3,500 N·s/m and regularises the calculation near zero relative velocity. The damper can only dissipate energy.

Both dampers see the same synthetic inputs. The standard bump starts at 0.50 s and follows a squared sine for 0.24 s. The rough-track stress case combines 1.25, 3.4 and 9 Hz sinusoids of amplitude 9, 5 and 2 mm with 0.4 s fades.

## Results and checks

Independent Python results use all 6,001 samples from 0 to 6 s at 1 ms spacing. RMS is unweighted. Peak travel is the largest absolute difference between body and wheel heights.

| Road | Damper | Body RMS (m/s²) | Peak travel (mm) |
| --- | --- | ---: | ---: |
| Bump | Fixed | 0.704 | 37.71 |
| Bump | Semi-active | 0.432 | 42.41 |
| Rough | Fixed | 1.098 | 24.38 |
| Rough | Semi-active | 0.823 | 27.86 |

SciPy RK45 traces produced the [chart](comparison.png) and replay. DOP853 supplied the reference CSV. The solvers agreed within 0.0001 m/s² and 0.01 mm. Damping bounds, dissipation, force balance and flat-road equilibrium passed in Python. Both MATLAB files passed static syntax checks. Native MATLAB execution, graphics, CSV export and the MATLAB regression remain unverified.

The model assumes continuous tyre contact, instantaneous damping changes and unrestricted stroke. It omits pitch, roll, bump stops and sensor noise. These synthetic results cannot establish real vehicle comfort or clearance.

[Virginia Tech, chapter 3 on quarter-car modelling](https://vtechworks.lib.vt.edu/server/api/core/bitstreams/9ae03d58-9bf9-44b2-80cd-e2b91ab846dd/content#page=36) gives background on semi-active suspension control.

AI assisted with the model, MATLAB code, independent numerical checks, figures and documentation.
