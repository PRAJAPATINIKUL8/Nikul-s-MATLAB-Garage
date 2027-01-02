# Nikul's MATLAB Garage

Nikul Prajapati  
M.Sc. Electrical Engineering and Information Technology (Automation), in progress · TH Deggendorf

## Project description

This collection explores vehicle control, numerical integration and sensor simulation. Each automotive example pairs a MATLAB function with a Simulink model and a set of input and output samples. The original diagrams and reports are kept alongside the revised work.

A useful starting point is the [cooling fan experiment](automotive/01-fan-control). On the same temperature trace, adding a 5 °C release band reduced the start count from four to two. The fan stayed on longer, so fewer starts alone do not establish an energy saving.

![Fan starts with and without hysteresis](results/fan.png)

## Run the examples

Clone the project or use **Code → Download ZIP** and extract it.

```bash
git clone https://github.com/PRAJAPATINIKUL8/Nikul-s-MATLAB-Garage.git
```

Set the repository root as the MATLAB current folder. Run the first command for the MATLAB checks and plots. The second requires Simulink.

```matlab
r = runGarage(true);
verifyModels
```

[runGarage.m](runGarage.m) checks 177 controller samples plus the motor, battery and lane-change calculations. [verifyModels.m](verifyModels.m) opens the 12 saved test benches individually, compares the embedded functions with the source and checks each output. Close other copies before running. The [full highway model](automotive/03-highway-assist/highway/README.md) is a separate simulation with additional toolbox requirements.

## Automotive projects

| Project | MATLAB source | Simulink model | Main check |
| --- | --- | --- | --- |
| [00 · Engine speed](automotive/00-engine-speed) | [engineSpeed](automotive/00-engine-speed/engineSpeed.m) | [SLX](automotive/00-engine-speed/Garage_engineSpeed.slx) | Both speed limits |
| [01 · Cooling fan](automotive/01-fan-control) | [fanControl](automotive/01-fan-control/fanControl.m) | [SLX](automotive/01-fan-control/Garage_fanControl.slx) | Starts under noisy demand |
| [02 · Seat belt](automotive/02-seat-belt) | [seatBeltWarning](automotive/02-seat-belt/seatBeltWarning.m) | [SLX](automotive/02-seat-belt/Garage_seatBeltWarning.slx) | Occupancy, buckle and speed threshold |
| [03 · Highway assistance](automotive/03-highway-assist) | [laneChange](automotive/03-highway-assist/laneChange.m) | [Steering](automotive/03-highway-assist/Garage_laneSteering.slx) · [MPC](automotive/03-highway-assist/Garage_HighwayMPC.slx) | Lateral offset and mode changes |
| [04 · Cruise control](automotive/04-cruise-control) | [cruiseControl](automotive/04-cruise-control/cruiseControl.m) | [SLX](automotive/04-cruise-control/Garage_cruiseControl.slx) | Brake priority and re-engagement |
| [05 · Display logic](automotive/05-display-logic) | [displayLogic](automotive/05-display-logic/displayLogic.m) | [SLX](automotive/05-display-logic/Garage_displayLogic.slx) | Voltage limits and request decoding |
| [06 · Wipers](automotive/06-wipers) | [Command](automotive/06-wipers/wiperControl.m) · [Rain](automotive/06-wipers/rainWiper.m) | [Command](automotive/06-wipers/Garage_wiperControl.slx) · [Rain](automotive/06-wipers/Garage_rainWiper.slx) | Timer reset and rain bands |
| [07 · Wheel speed](automotive/07-wheel-speed) | [wheelSpeed](automotive/07-wheel-speed/wheelSpeed.m) | [SLX](automotive/07-wheel-speed/Garage_wheelSpeed.slx) | All 16 health masks |
| [08 · Interior light](automotive/08-interior-light) | [interiorLight](automotive/08-interior-light/interiorLight.m) | [SLX](automotive/08-interior-light/Garage_interiorLight.slx) | All eight input combinations |
| [09 · Instrument cluster](automotive/09-instrument-cluster) | [clusterSpeed](automotive/09-instrument-cluster/clusterSpeed.m) | [SLX](automotive/09-instrument-cluster/Garage_clusterSpeed.slx) | Filtering and invalid readings |
| [10 · Vehicle dynamics](automotive/10-vehicle-dynamics) | [vehicleStep](automotive/10-vehicle-dynamics/vehicleStep.m) | [SLX](automotive/10-vehicle-dynamics/Garage_vehicleStep.slx) | Acceleration and coasting |
| [11 · Quarter-car suspension](automotive/11-quarter-car-suspension) | [quarterCar.m](automotive/11-quarter-car-suspension/quarterCar.m) | Standalone MATLAB | Body acceleration RMS and peak travel · [separate test](automotive/11-quarter-car-suspension/testQuarterCar.m) |
| [12 · Traction motor thermal derating](automotive/12-motor-thermal-derating) | [motorThermalDerating.m](automotive/12-motor-thermal-derating/motorThermalDerating.m) | Standalone MATLAB | Peak winding temperature and unmet torque · [separate test](automotive/12-motor-thermal-derating/testMotorThermalDerating.m) |
| [13 · Regenerative brake blending](automotive/13-regenerative-braking) | [regenerativeBraking.m](automotive/13-regenerative-braking/regenerativeBraking.m) | Standalone MATLAB | Energy balance and friction demand · [separate test](automotive/13-regenerative-braking/testRegenerativeBraking.m) |
| [14 · Tyre pressure diagnostics](automotive/14-tyre-pressure-diagnostics) | [tyrePressureDiagnostics.m](automotive/14-tyre-pressure-diagnostics/tyrePressureDiagnostics.m) | Standalone MATLAB | False leak alarms and detection delay · [separate test](automotive/14-tyre-pressure-diagnostics/testTyrePressureDiagnostics.m) |

## Numerical studies and coursework

- [EV battery state of charge](studies/ev-battery) compares Euler, Heun, RK4 and ode45 with an analytical integral. [MATLAB source](studies/ev-battery/batterySOC.m) · [Error plot](results/battery.png)
- [Motor energy](studies/motor-energy) integrates the original load profile and tests uneven sample times. [MATLAB source](studies/motor-energy/motor_energy_efficiency_nikul.m) · [Energy plot](results/energy.png)
- [Contactless Sensor Systems](T.H.DEGGENDORF/README.md) contains the Python notebooks on Fourier transforms and ultrasound interference.
- [AUTOSAR](modeling/autosar) and [modeling guidelines](modeling/guidelines) contain the component and review exercises.
- [Data-centre cooling diagnostics](Data-Centre-Cooling-Diagnostics) is maintained in the Control Systems repository.

## Testing and limitations

The revised models were tested in MATLAB Online and Simulink R2026b. Inputs are synthetic. These are educational simulations. The [validation record](docs/validation.md) separates numerical checks from the short runs of the original models. It also identifies four original models with errors and two empty diagrams.

[Demo and setup](docs/demo.md) · [Test vectors](garageCases.m) · [Rebuild the models](buildGarage.m) · [Results and CSV files](results/README.md) · [Historical Model Advisor reports](docs/advisor.md)

## Use of AI

AI assisted with the repository review, MATLAB and Simulink development, test execution, plots and documentation.
