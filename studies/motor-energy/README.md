# Motor energy from sampled power

Nikul Prajapati · Numerical integration

[MATLAB source](motor_energy_efficiency_nikul.m) · [Original 11-point profile and integrated energy](../../results/traces/motorEnergy.csv)

The function integrates electrical power in kW against time in seconds. A kW·s is one kJ. Divide by 3600 to convert kJ to kWh. Negative power reduces net energy. The historical filename mentions efficiency, which would require a second measurement of mechanical output.

## Run

From this directory, use the built-in profile or pass two equal-length vectors with strictly increasing times.

```matlab
motor_energy_efficiency_nikul
r = motor_energy_efficiency_nikul([0 1 4],[0 2 8],false);
disp([r.leftKJ r.energyKJ r.trapzKJ])
```

The default example gives **107 kJ** or **0.02972 kWh**. Left rectangles and trapezoids agree here because the grid is uniform and both endpoints are zero. On the uneven ramp above, a left hold gives 6 kJ and trapezoids give 16 kJ. Linear interpolation is exact for that ramp.

![Sampled motor power and cumulative energy](../../results/energy.png)

The MATLAB checks include reversed power, mismatched lengths and repeated timestamps. [trapz documentation](https://www.mathworks.com/help/matlab/ref/trapz.html) · [Checks](../../tests/checkGarage.m) · [Project index](../../README.md)
