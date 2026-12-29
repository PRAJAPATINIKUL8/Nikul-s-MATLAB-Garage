# Fourier transform pairs and two-source interference

Nikul Prajapati · Contactless Sensor Systems · TH Deggendorf · WS 2026/27

The first notebook compares a sampled rectangle with its continuous sinc transform. The second uses two coherent ultrasound sources to compare the spherical-wave field with a far-field approximation.

| Experiment | Numerical check |
| --- | --- |
| [Week 02 · Fourier transform pairs](Nikul_Week_02_Fourier_Transform_Pairs.ipynb) | All three unit-area pulses have a DC value of 1. The 50% train has no even nonzero harmonics. |
| [Lab 03 · Double slit](LAB_ASSIGNMENT_03/Lab_Assignment_03_Nikul_Prajapati.ipynb) | At 0.6 m the predicted fringe spacing is 88.86 mm. RMS amplitude error is 0.77% of the numerical peak across the full observation line. |

[Fourier review questions](Nikul_Week_02_Viva_Preparation.md) · [Wavefield and amplitude plots](LAB_ASSIGNMENT_03/figures)

## Run

From this directory, create a Python environment and open Jupyter.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt notebook ipykernel
python -m notebook
```

On Windows use `.venv\Scripts\activate` in Command Prompt. Select the same Python environment in either notebook. Run the cells in order. The lab writes four figures under `figures/` relative to the notebook's working directory. Running it again replaces those figures.

Both notebooks use synthetic data. The code cells and assertions ran under Python 3.12.16 with NumPy 2.3.5 and Matplotlib 3.10.8. Both files passed notebook schema validation. The ultrasound model assumes an unbounded medium and ignores absorption and transducer directivity.

The FFT uses a half-sample phase correction for the centered time grid. See [NumPy's frequency ordering](https://numpy.org/doc/stable/reference/generated/numpy.fft.fftshift.html) and [normalized sinc](https://numpy.org/doc/stable/reference/generated/numpy.sinc.html).

AI assisted with the portability changes, numerical checks and documentation.
