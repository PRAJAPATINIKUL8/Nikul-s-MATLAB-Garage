function [shownKph, filteredKph] = clusterSpeed(inputKph, valid, previousKph)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%CLUSTERSPEED Limit the input before filtering. Keep fractional state.
filteredKph = previousKph;
if valid == 1 && isfinite(inputKph)
    limited = min(250, max(0, inputKph));
    filteredKph = previousKph + 0.25*(limited-previousKph);
end
shownKph = round(filteredKph);
end
