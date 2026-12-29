# EV battery state of charge

Nikul Prajapati · Numerical methods

The original repository contained a short description of a battery study. This implementation supplies the missing model and measures the error against an analytical solution. All current readings are synthetic.

[MATLAB source](batterySOC.m) · [Output samples](../../results/traces/batterySOC.csv)

## Run

In this directory, run the following in MATLAB.

```matlab
r = batterySOC(15,true);
r.maxErrorPP
fine = batterySOC(7.5,false);
fine.maxErrorPP
```

The example starts at 80% charge with a fixed 60 Ah capacity. Positive current discharges the pack. With time in seconds, the current is `24 + 42 sin(ωt) + 10 cos(2ωt)` amperes, where `ω = 2π/180`. The rate of change is `−100 I(t)/(3600 × 60)` percentage points per second.

The analytical charge follows from the antiderivative of the current. With this time-only derivative, the two middle Runge–Kutta slopes coincide. The fixed-step solvers take a shortened last step when needed. The adaptive solver uses the same reporting times with its own internal steps.

![Charge and error at matching output times](../../results/battery.png)

## Measured errors

The exact final charge at 600 s is **72.5552%**. Full-precision MATLAB results for the default output grid give the following peak absolute errors.

| Method | Percentage points |
| --- | ---: |
| Forward Euler | 0.202493 |
| Heun | 0.029204 |
| Classical RK4 | 0.00005214 |
| MATLAB ode45 | 5.21 × 10⁻¹¹ |

Halving the step reduced the maximum error of all three fixed-step methods in this example. The comparison uses the full set of output times because error can cancel after a complete current cycle. The study assumes ideal coulomb counting. It excludes capacity fade, losses, voltage dynamics and temperature.

[MATLAB ode45](https://www.mathworks.com/help/matlab/ref/ode45.html) · [Tests](../../tests/checkGarage.m) · [Project index](../../README.md)
