function fig = trajectory_plot_lanechange(data, wheelbase, dt)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%TRAJECTORY_PLOT_LANECHANGE Replay [x y yawRad xRef yRef] at dt seconds.
if nargin < 3, dt = 0.1; end
if nargin < 2, wheelbase = 2.33; end
validateattributes(dt,{'numeric'},{'real','scalar','finite','positive'});
validateattributes(data,{'numeric'},{'real','finite','2d','ncols',5});
time = (0:size(data,1)-1)'*dt;
fig = Lateralmoviefcn([data time],data(:,2)-data(:,5),wheelbase);
end
