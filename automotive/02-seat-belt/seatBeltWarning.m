function warningOn = seatBeltWarning(occupied, buckled, speedKph, thresholdKph)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%SEATBELTWARNING A strict speed comparison with an explicit threshold.
warningOn = double(occupied == 1 && buckled == 0 && speedKph > thresholdKph);
end
