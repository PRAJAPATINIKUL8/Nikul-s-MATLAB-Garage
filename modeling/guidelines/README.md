# Modeling guideline exercises

Nikul Prajapati

These four examples deliberately contain modeling issues. Their original filenames identify each exercise. A successful simulation does not establish guideline compliance.

| Model | Diagram to inspect |
| --- | --- |
| [jc_0111](jc_0111_incorrect.slx) | Subsystem containing a gain |
| [jc_0121](jc_0121_incorrect.slx) | Constant inputs to a sum |
| [jc_0131](jc_0131_incorrect.slx) | Comparison feeding a scope |
| [jc_0141](jc_0141_incorrect.slx) | Switch with a sinusoidal input |

For example, open this folder in MATLAB and run `open_system('jc_0131_incorrect.slx')`. To compare two versions, save a copy and run the same Model Advisor check selection on each. All four originals ran for 0.1 s in the archive check. No new guideline audit was run.

[Historical reports](../../docs/advisor.md) · [Reworked display example](../../automotive/05-display-logic/README.md)
