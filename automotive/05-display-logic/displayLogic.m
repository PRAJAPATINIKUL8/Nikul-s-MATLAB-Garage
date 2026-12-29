function displayCode = displayLogic(volts, request, enabled)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%DISPLAYLOGIC Gate the display by voltage and enable before selecting a mode.
% Requests 0/1/2 mean off/on/standby. Unknown requests blank the display.
displayCode = 0;
if enabled == 1 && volts >= 30 && volts <= 50
    if request == 0
        displayCode = 2;
    elseif request == 1
        displayCode = 1;
    elseif request == 2
        displayCode = 3;
    end
end
end
