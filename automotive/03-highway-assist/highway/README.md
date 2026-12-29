# Highway assistance with model predictive control

Nikul Prajapati · MATLAB and Simulink

[Repaired model](../Garage_HighwayMPC.slx) · [Repair script](rebuildHighway.m) · [Lateral measurements](../../../results/traces/highwayMPC.csv) · [Original model](Highway_Assist.slx)

The original R2021a diagram combines longitudinal control, a Stateflow mode manager, vehicle dynamics and a lane-keeping controller. The revised model uses synthetic inputs and keeps its parameters in the model workspace. It was built with Simulink R2026b, Stateflow and Model Predictive Control Toolbox.

## Replay the saved model

Run from the repository root in MATLAB.

```matlab
cd automotive/03-highway-assist
out = sim('Garage_HighwayMPC');
disp(out.tout(end))
disp(max(abs(out.cross_track.Data(:))))
```

To reconstruct the repair on a fresh copy, start in this `highway` directory and run `[file,out] = rebuildHighway;`. The script saves a new SLX under the repository's ignored `build` directory, reloads it and tests the result. Close an open copy of the same model first.

## Changes to the original controller

- The original preview mask reads the base workspace directly. The repaired mask uses model parameters. [highwayReference.m](highwayReference.m) supplies a ten-second path with a 3.6 m lateral shift and 0.1 s reference spacing.
- A three-element signal was connected to a scalar integrator. The new block computes the small-angle derivative of lateral error, `vy + vx × heading error`, before integration.
- The previous hands-on status feeds the driver-attention decision through a 0.1 s delay. A switch selects the required hand-contact condition. This removes a circular dependency between the mode chart and mutually exclusive action branches.
- Test inputs request assistance at 0.3 s, supply valid lane confidence, signal no hardware fault and apply a turn request at 8.5 s. Six unused routing tags now feed logged signals.

## Observed behavior

The simulation reached 10.00 s. The active subsystem logged 730 records from 0.3000 through 6.4859 s. Peak absolute lateral deviation was 8.11 mm and peak absolute relative yaw was 0.00182 rad. The variable-step solver can record the same time at more than one event boundary. The CSV retains those rows.

Host speed fell from 20.00 to 8.37 m/s. The original availability rule requires speed above 9 m/s. The assist interval ended before the turn request. This run does not demonstrate turn-signal cancellation or continuous tracking for the full ten seconds.

The original block uses rear stiffness 1,554,494.663 and front stiffness 155,494.663. The repair preserves these uncalibrated values. A legacy Signal Builder warning remains in R2026b. Use this model to inspect control flow, timing and signal dimensions. Do not interpret the errors as road-test performance.

## Alternative paths

With Automated Driving Toolbox and the camera intrinsics support used by the exported scenarios, run the following in this directory.

```matlab
frames = scenario1();
garagePath = highwayReference(frames,1);
Highway_Assist_init
```

The three generators returned 33, 266 and 76 frames in the native run. The path converter selects an actor by ID, preserves the time intervals, converts yaw rate to rad/s and divides by positive planar speed. The older `scenerio1` through `scenerio3` names still work. The original MAT files are scenario-design sessions. Running the initialization script alone does not repair the original diagram or change the self-contained model.

For an animated replay of the separate kinematic example, start in `automotive/03-highway-assist`.

```matlab
r = laneChange(false);
addpath('highway')
data = [r.xM r.yM r.headingRad r.xM r.referenceM r.timeS];
fig = Lateralmoviefcn(data,r.offsetM,2.33);
```

[Lane-keeping block](https://www.mathworks.com/help/mpc/ref/lanekeepingassistsystem.html) · [Actor poses](https://www.mathworks.com/help/driving/ref/drivingscenario.actorposes.html) · [Model workspace](https://www.mathworks.com/help/simulink/slref/simulink.modelworkspace.assignin.html)
