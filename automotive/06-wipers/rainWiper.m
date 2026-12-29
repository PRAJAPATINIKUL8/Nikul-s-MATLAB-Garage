function speed = rainWiper(density)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%RAINWIPER Reproduce the three bands of the separate rain-density chart.
% The historical chart has no dry state. Values are model units.
if density < 40
    speed = 100;
elseif density < 80
    speed = 200;
else
    speed = 500;
end
end
