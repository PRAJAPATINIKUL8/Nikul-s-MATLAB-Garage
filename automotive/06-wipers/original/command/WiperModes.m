classdef WiperModes < Simulink.IntEnumType
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
    % Numeric values match the command interface in wiperControl.
    enumeration
        OFF(0)
        INTERMITTENT(1)
        LOW(2)
        HIGH(3)
    end
end
