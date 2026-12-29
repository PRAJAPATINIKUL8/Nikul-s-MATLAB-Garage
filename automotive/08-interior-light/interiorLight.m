function led = interiorLight(autoMode, anyDoorOpen, manualSwitch)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%INTERIORLIGHT Select one input using the two lighting requirements.
led = double((autoMode == 1 && anyDoorOpen == 1) || ...
             (autoMode == 0 && manualSwitch == 1));
end
