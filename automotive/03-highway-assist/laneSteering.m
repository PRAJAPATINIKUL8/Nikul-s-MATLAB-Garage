function steerRad = laneSteering(offsetM, headingRad, curvaturePerM)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%LANESTEERING Bicycle feedforward with lateral and heading feedback.
% Errors are vehicle minus path. Positive steering turns left.
wheelbaseM = 2.33;
raw = atan(wheelbaseM*curvaturePerM) - 0.045*offsetM - 0.52*headingRad;
steerRad = min(0.5, max(-0.5, raw));
end
