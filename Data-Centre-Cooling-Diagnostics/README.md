# Data centre cooling fault detection

How long does it take to tell a coolant leak from a noisy sensor reading? In this six-minute simulation, the leak starts at **141 s**. The alarm appears at **147 s** in the standard run and **154 s** in the stress test.

The dashboard lets you compare the injected fault with the detector’s decision, pause the replay and export the complete time series.

## Try it in MATLAB

Download [NikulCoolingDiagnostics.m](NikulCoolingDiagnostics.m) and open it in [MATLAB Online](https://matlab.mathworks.com/) or desktop MATLAB. Click **Run** or type `NikulCoolingDiagnostics` in the Command Window. The file generates its own sensor data and needs no hardware or input files.

1. Pause the replay and drag the slider to **141 s**. Watch the flow gap and compare the two labels.
2. Select **Run stress test** and revisit the same interval. The fault develops more slowly and the simulated sensor noise has three times the amplitude.
3. Choose **Save CSV** to export all 361 samples from the selected run.

<img src="LeakDetection.png" width="560" alt="The flow gap first exceeds 0.41 litres per second after 4 seconds in the standard run and 11 seconds under stress. The alarms follow two samples later.">

## How the detector decides

The model samples once per second. It changes state after three consecutive matching classifications, including when it returns to normal. The detector only reads the three signals below. The injected labels are used to score and display its decisions.

| Code | State | Rule | Standard delay | Stress delay |
|---|---|---|---:|---:|
| 0 | Normal | No threshold crossed | — | — |
| 1 | Blocked filter | Filter pressure drop above 102 Pa | 6 s | 8 s |
| 2 | Coolant leak | Inlet flow minus outlet flow above 0.41 L/s | 6 s | 13 s |
| 3 | Fan degradation | Fan speed below 76% of nominal | 6 s | 8 s |

The leak illustrates why the delay exceeds the confirmation time. In the stress run the gap first crosses the threshold at 152 s. Samples at 153 and 154 s confirm the alarm. Eleven of the thirteen seconds pass **before the first crossing**.

## Reproduce the results

Run from this directory. The first argument disables the dashboard. The second selects the stress case.

```matlab
[standard, normalSummary] = NikulCoolingDiagnostics(false, false);
[stress, stressSummary] = NikulCoolingDiagnostics(false, true);
disp(normalSummary)
disp(stressSummary)
disp(stress(stress.Time_s >= 141 & stress.Time_s <= 154, ...
    {'Time_s','Gap_Lps','Injected','Detected'}))
```

With both MATLAB files in the same folder, run `checkCoolingDiagnostics` to check the sample counts, alarm delays, correct labels and false alarm starts against the reference values.

| Metric | Standard | Stress |
|---|---:|---:|
| Matching labels | 337 / 361 | 326 / 361 |
| Sample accuracy | 93.35% | 90.30% |
| False alarm starts during normal operation | 0 | 0 |

Accuracy counts matching labels at every timestamp, including the recovery periods. A lingering alarm after a fault clears reduces accuracy without counting as a new false alarm.

## Scope

These values and the plot come from an independent calculation of the synthetic signals and rules in [the simulation](NikulCoolingDiagnostics.m#L176-L207). Each run contains one example of each fault, with no overlap. The thresholds are illustrative. These runs cannot establish field reliability or safe alarm settings for a working facility.

Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
