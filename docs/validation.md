# Validation record

Nikul Prajapati · 29 December 2026  
MATLAB Online R2026b Update 2 · Simulink R2026b

## Revised projects

[runGarage.m](../runGarage.m) ran in MATLAB with and without plots. [buildGarage.m](../buildGarage.m) built, saved, reloaded and simulated all 12 controller test benches. [verifyModels.m](../verifyModels.m) repeated the checks on the distributed files. The full highway MPC simulation is separate.

| Test | Observed result |
| --- | --- |
| [Controller vectors](../garageCases.m) | All 177 input rows passed in both MATLAB and Simulink. The test compares every output column. |
| [Cooling fan](../results/traces/fanControl.csv) | Two starts with hysteresis and four with the single threshold. The revised command stayed on for eight samples versus four. |
| [Wheel sensors](../results/traces/wheelSpeed.csv) | All 16 health masks checked. Eleven produced a valid mean and five reported too few sensors. |
| [Vehicle motion](../results/traces/vehicleStep.csv) | All 25 drive steps and 25 coast steps matched the closed-form solution. |
| [Motor energy](../studies/motor-energy) | 107 kJ on the supplied data. Uneven time steps gave 6 kJ by left hold and 16 kJ by trapezoids. |
| [Battery charge](../studies/ev-battery) | The analytical endpoint was 72.5552%. At a 15 s interval the peak RK4 error was 0.00005214 percentage points. |
| [Kinematic lane change](../automotive/03-highway-assist) | 201 samples over 10 s. RMS lateral offset was 6.44 mm against a 2.719 m straight-line baseline. |
| [Full highway model](../automotive/03-highway-assist/highway) | The simulation reached 10 s. The active subsystem recorded 730 samples from 0.3000 to 6.4859 s. The saved model reproduced the lateral data with the setup variables cleared. |
| [Driving scenarios](../automotive/03-highway-assist/highway/highwayReference.m) | The three scenario generators returned 33, 266 and 76 frames. Each was converted to a time-based reference. |

The test benches compare the embedded function with its source, then check logged times and outputs to an absolute tolerance of 10⁻⁹. Each delayed input starts at zero. MATLAB and Simulink share the same controller code and expected vectors. Agreement shows that sampling, state feedback and logging preserve the tested behavior. The vectors cannot establish that the specifications cover every operating case.

[Additional MATLAB checks](../tests/checkGarage.m) cover bad time grids, regenerative power, a shortened final integration step, actuator limits, invalid wheel readings, changing actor order and missing actors. The [results directory](../results/README.md) contains the measurements and export instructions.

## Original diagrams

[auditOriginals.m](../auditOriginals.m) loaded each of the 28 distinct historical diagrams in its own directory. **22 completed a 0.1 s run, four raised errors and two had no root blocks.** The short run screens for loading and simulation errors. Some diagrams intentionally illustrate guideline violations.

| Original | What happened | Working example |
| --- | --- | --- |
| [Highway_Assist](../automotive/03-highway-assist/highway/Highway_Assist.slx) | A preview mask depended on the base workspace. Initializing it separately exposed a vector feeding a scalar integrator. | [Repaired MPC model](../automotive/03-highway-assist/Garage_HighwayMPC.slx) |
| [wipercontrol](../automotive/06-wipers/original/command/wipercontrol.slx) | Signal dimensions could not be resolved during compilation. | [Timed command logic](../automotive/06-wipers/Garage_wiperControl.slx) |
| [Interior_Light_Control](../automotive/08-interior-light/original/requirements/Interior_Light_Control.slx) | Parsing failed in Manual_Mode. The top-level wiring is incomplete. | [Switch and door logic](../automotive/08-interior-light/Garage_interiorLight.slx) |
| [Standalone TFT cluster](../automotive/09-instrument-cluster/original/standalone/TFT_Cluster_Model.slx) | The model could not update. The original dictionary variant ran. | [Speed display](../automotive/09-instrument-cluster/Garage_clusterSpeed.slx) |
| [Both HighwayAssistant diagrams](../automotive/03-highway-assist/original) | Both have empty root diagrams. The associated dictionaries are retained. | [Steering controller](../automotive/03-highway-assist/Garage_laneSteering.slx) |

The originals are kept for comparison. Their file contents are unchanged. The earlier tree contained a second identical copy of the cruise diagram. The [previous revision](https://github.com/PRAJAPATINIKUL8/Nikul-s-MATLAB-Garage/tree/7f1117815a3a2cf9bec00ebbccc671e8e820d401) retains the original directory layout and generated build files. The nine [Model Advisor reports](advisor.md) describe their own 2025 runs.

## Coursework and file checks

Both [sensor notebooks](../T.H.DEGGENDORF/README.md) passed notebook schema validation. All ten code cells ran in order with a noninteractive plotting backend. The three Fourier pulse areas were unity. The ultrasound example gave a predicted fringe spacing of 88.86 mm and a normalized RMS amplitude difference of 0.77%. The six [AUTOSAR exports](../modeling/autosar) parsed as XML. Both components declare a 0.2 s timing event.

Run `python3 tests/check_repository.py` from the repository root to check local links, the model containers, embedded source, AUTOSAR event periods, saved notebook outputs and the numerical summaries. This offline check requires only the Python standard library. Run the MATLAB checks separately to execute the models.

## Scope

All inputs are simulated. No road trial, hardware test, ECU integration, code-generation qualification or safety assessment was performed. Compatibility with earlier MATLAB releases was not tested. The highway model still issues a legacy Signal Builder warning. The speed condition ended assistance before the turn request, so turn-signal cancellation remains untested.

[Demo](demo.md) · [Project index](../README.md)
