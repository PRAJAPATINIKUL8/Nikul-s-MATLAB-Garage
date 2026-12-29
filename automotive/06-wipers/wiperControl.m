function [speed, nextTick] = wiperControl(command, service, tick)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%WIPERCONTROL One 100 ms sample. Intermittent mode wipes for 1 s every 4 s.
% A service request, an unknown command or OFF clears the intermittent phase.
speed = 0;
nextTick = 0;
if service == 0
    if command == 1
        if tick < 10
            speed = 50;
        end
        nextTick = mod(tick+1, 40);
    elseif command == 2
        speed = 50;
    elseif command == 3
        speed = 100;
    end
end
end
