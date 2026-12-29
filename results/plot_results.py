"""Render the numerical results from the committed MATLAB traces."""
# Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
MARK = "Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf."
INK = "#162e44"
BLUE = "#146baf"
TEAL = "#007969"
RUST = "#bc4622"
MUTED = "#496172"
GRID = "#dbe4e9"


def load(trace):
    return np.genfromtxt(HERE / "traces" / (trace + ".csv"), delimiter=",", names=True)


def sheet(title, subtitle):
    fig = plt.figure(figsize=(11, 6), facecolor="white")
    fig.text(.09, .914, title, size=20, color=INK, fontweight="bold")
    fig.text(.09, .855, subtitle, size=11, color=MUTED)
    fig.text(.09, .028, MARK, color=MUTED, size=8.5)
    return fig


def axes(fig, rect):
    a = fig.add_axes(rect)
    a.spines[["top", "left", "right"]].set_visible(False)
    a.spines["bottom"].set_color(GRID)
    a.tick_params(labelsize=10, colors=MUTED, length=0, pad=6)
    a.grid(axis="y", color=GRID, lw=.85)
    a.set_axisbelow(True)
    return a


def save(fig, name):
    fig.savefig(HERE / (name + ".png"), dpi=150, metadata={"Author": MARK})
    plt.close(fig)


def fan():
    d = load("fanControl")
    t = d["time_s"]
    fig = sheet("Fan starts under a fluctuating temperature",
                "One-second samples  /  The speed gate closes at 9 s. Air conditioning overrides it at 10 s.")
    a = axes(fig, [.09, .52, .87, .24])
    a.set_title("Coolant temperature (°C)", loc="left", fontsize=11, color=INK, pad=8)
    a.plot(t, d["TempC"], color=INK, marker="o", lw=2, markersize=5)
    a.set(ylim=(83, 97), yticks=[85, 90, 95], xlim=(0, 12))
    a.set_xticks([])
    for y, label in [(85, "Release at 85"), (90, "Start above 90")]:
        a.axhline(y, ls="--", color=MUTED, lw=1.1)
        a.text(11.9, y+.7, label, ha="right", fontsize=9, color=MUTED)
    b = axes(fig, [.09, .18, .87, .26])
    for y, key, color, label in [(1, "Baseline", RUST, "Single threshold"),
                                  (0, "FanOn", TEAL, "With hysteresis")]:
        data = d[key]
        starts = np.count_nonzero(np.diff(np.r_[0, data]) == 1)
        b.bar(t, .35*data, bottom=y+.08, color=color, align="edge", width=1.0)
        b.text(0, y+.61, f"{label}   ·   {starts} starts", color=color, weight="bold")
    b.set(xlim=(0, 12), ylim=(0, 2), yticks=[], xticks=np.arange(13))
    b.set_xlabel("Time (s)     /     Filled intervals indicate fan on", color=MUTED, labelpad=6)
    save(fig, "fan")


def lane():
    d = load("laneChange")
    err = d["offset_m"]*1000
    rms = np.sqrt(np.mean(err**2))
    fig = sheet("Lateral tracking through a 3.6 m lane change",
                f"Kinematic bicycle model  /  20 m/s  /  {rms:.2f} mm RMS offset  /  {abs(err).max():.2f} mm peak offset")
    x = d["x_m"]
    for row in [0, 1]:
        a = axes(fig, [.10, .535 if row == 0 else .18, .86, .235])
        a.set(xlim=(0, 200), xticks=np.arange(0, 201, 25))
        a.axvspan(25, 125, color="#eaf4f5", zorder=-5)
        if row == 0:
            a.plot(x, d["y_m"], lw=3.5, color=TEAL, label="Vehicle")
            a.plot(x, d["reference_m"], lw=1.7, color=INK, ls="--", label="Reference")
            a.set(ylim=(-2.4, 2.4), yticks=[-1.8, 0, 1.8])
            a.set_ylabel("Lateral position (m)", color=INK)
            a.legend(loc="lower right", frameon=False, ncol=2, fontsize=10)
        else:
            a.plot(x, err, color=BLUE, lw=2.3)
            a.fill_between(x, 0, err, color=BLUE, alpha=.12)
            a.set(ylim=(-16, 16), yticks=[-12, 0, 12])
            a.set_ylabel("Offset (mm)", color=INK)
            a.set_xlabel("Longitudinal position (m)", color=MUTED, labelpad=6)
    save(fig, "lane")


def battery():
    d = load("batterySOC")
    fig = sheet("Battery state of charge over ten minutes",
                "60 Ah capacity  /  80% initial charge  /  15 s output interval  /  Negative current recovers charge")
    t = d["time_s"]/60
    a = axes(fig, [.09, .54, .87, .245])
    a.plot(t, d["exact_pct"], color=TEAL, lw=2.6, label="Analytical charge")
    a.plot(t, d["Euler_pct"], color=RUST, ls="--", lw=1.65, label="Euler")
    a.set(xlim=(0, 10), xticks=np.arange(11), yticks=[72, 74, 76, 78, 80])
    a.set_ylabel("Charge (%)", color=INK)
    a.legend(loc="upper right", ncol=2, frameon=False)
    b = axes(fig, [.09, .18, .87, .23])
    for name, color in zip(["Euler", "Heun", "RK4", "ode45"], [RUST, BLUE, TEAL, INK]):
        err = abs(d[name+"_pct"]-d["exact_pct"])
        b.plot(t, np.maximum(err, 1e-12), label=name, color=color, lw=1.6)
    b.set(yscale="log", xlim=(0, 10), xticks=np.arange(11), ylim=(5e-13, 1))
    b.set_yticks([1, 1e-4, 1e-8, 1e-12])
    b.set_ylabel("Error (pp)", color=INK)
    b.legend(loc="upper center", bbox_to_anchor=(.5, 1.32), ncol=4, frameon=False, fontsize=9)
    b.set_xlabel("Time (min)     /     Absolute error in percentage points, clipped below 10⁻¹²", color=MUTED)
    save(fig, "battery")


def energy():
    d = load("motorEnergy")
    fig = sheet("From sampled motor power to energy",
                "Ten-second load cycle  /  107 kJ net electrical input  /  0.02972 kWh")
    t = d["time_s"]
    for i, (key, color, label) in enumerate([("power_kW", BLUE, "Power (kW)"),
                                              ("energy_kJ", TEAL, "Energy (kJ)")]):
        a = axes(fig, [.10, .54 if i == 0 else .18, .86, .24])
        a.plot(t, d[key], color=color, lw=2.3, marker="o", markersize=5)
        a.fill_between(t, d[key], color=color, alpha=.1)
        a.set(xlim=(0, 10), xticks=np.arange(11), ylim=(0, np.max(d[key])*1.1))
        a.set_ylabel(label, color=INK)
        if i == 1:
            a.set_xlabel("Time (s)", color=MUTED)
    save(fig, "energy")


if __name__ == "__main__":
    fan()
    lane()
    battery()
    energy()
