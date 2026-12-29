function [mode, throttle] = cruiseControl(enabled, setPulse, brake, speedKph, targetKph, priorMode)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%CRUISECONTROL Brake cancels engagement. A fresh set event re-arms it.
% 0 off, 1 standby, 2 tracking. The caller supplies one-sample set pulses.
mode = 0;
throttle = 0;
if enabled == 1
    mode = 1;
    if brake == 0 && targetKph > 0 && (setPulse == 1 || priorMode == 2)
        mode = 2;
        throttle = min(1, max(0, 0.08*(targetKph-speedKph)));
    end
end
end
