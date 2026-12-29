function [speedKph, valid, count] = wheelSpeed(fl, fr, rl, rr, okFL, okFR, okRL, okRR)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%WHEELSPEED Average healthy wheel sensors. Zero alone cannot signal failure.
readings = [fl fr rl rr];
flags = [okFL okFR okRL okRR];
total = 0;
count = 0;
for k = 1:4
    if flags(k) == 1 && isfinite(readings(k)) && readings(k) >= 0
        total = total + readings(k);
        count = count + 1;
    end
end
valid = double(count >= 2);
speedKph = 0;
if valid
    speedKph = total/count;
end
end
