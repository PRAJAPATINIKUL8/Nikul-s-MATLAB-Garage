# AUTOSAR component exercises

Nikul Prajapati · Assignment 11

Both diagrams contain an atomic subsystem with 20 input-to-output paths. The original component, datatype and implementation descriptions are grouped with their source model. Both component descriptions specify a 0.2 s timing event.

| Version | Model | Original interface exports |
| --- | --- | --- |
| Named component | [my_autosar_swc.slx](my_autosar_swc/my_autosar_swc.slx) | [ARXML files](my_autosar_swc/interfaces) |
| Second variant | [untitled1.slx](untitled1/untitled1.slx) | [ARXML files](untitled1/interfaces) |

From this directory use `open_system('my_autosar_swc/my_autosar_swc.slx')` and open the atomic subsystem to inspect routing. These are isolated pass-through exercises. The signals in the subsystem have no matching external stimuli at the model root.

Both original models completed a 0.1 s simulation. The six ARXML files passed XML parsing. This check covers neither a full event period nor ECU integration, code generation or AUTOSAR schema validation. The original local compiler products remain in the [earlier revision](https://github.com/PRAJAPATINIKUL8/Nikul-s-MATLAB-Garage/tree/7f1117815a3a2cf9bec00ebbccc671e8e820d401).

[Validation](../../docs/validation.md) · [Project index](../../README.md)
