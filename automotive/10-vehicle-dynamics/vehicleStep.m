function speedMps = vehicleStep(forceN, previousMps)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%VEHICLESTEP Exact one-second step for m*dv/dt = force - drag*v.
% Force is piecewise constant. A negative force allows reverse motion.
massKg = 1000;
dragNsPerM = 40;
decay = exp(-dragNsPerM/massKg);
speedMps = decay*previousMps + (1-decay)*forceN/dragNsPerM;
end
