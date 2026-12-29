function [rpm, raw] = engineSpeed(x, y)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%ENGINESPEED Apply both limits from the original speed requirements.
raw = 100*x - 50*y + 400;
rpm = min(3000, max(100, raw));
end
