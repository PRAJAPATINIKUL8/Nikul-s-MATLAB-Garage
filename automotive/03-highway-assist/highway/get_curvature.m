function md = get_curvature(speedMps, yawRateRadS, timeS)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%GET_CURVATURE Signed curvature in 1/m, as a time-stamped Simulink signal.
validateattributes(timeS,{'numeric'},{'real','finite','vector','nonempty'});
validateattributes(speedMps,{'numeric'},{'real','finite','positive','vector'});
validateattributes(yawRateRadS,{'numeric'},{'real','finite','vector'});
t = double(timeS(:));
v = double(speedMps(:));
rate = double(yawRateRadS(:));
if numel(rate) ~= numel(t) || (~isscalar(v) && numel(v) ~= numel(t)) || any(diff(t)<=0)
    error('Garage:CurvatureGrid','Use matched vectors, positive speed and increasing time.');
end
md.time = t;
md.signals.values = rate./v;
md.signals.dimensions = 1;
end
