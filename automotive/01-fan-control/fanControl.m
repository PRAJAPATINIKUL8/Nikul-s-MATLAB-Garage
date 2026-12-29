function [fanOn, baseline] = fanControl(tempC, speedKph, ac, wasOn)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%FANCONTROL Compare the original gate with a five-degree release band.
enabled = (speedKph < 20 || ac == 1);
baseline = double(enabled && tempC > 90);
fanOn = double(enabled && (tempC > 90 || (wasOn == 1 && tempC > 85)));
end
