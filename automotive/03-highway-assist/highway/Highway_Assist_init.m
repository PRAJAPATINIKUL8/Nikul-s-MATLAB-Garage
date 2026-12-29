%% Workspace parameters for Highway_Assist.slx
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% Use a locally generated path unless a scenario has been chosen explicitly.
% Example: garagePath = highwayReference(scenario1()); Highway_Assist_init
if ~exist('garagePath','var')
    garagePath = highwayReference();
end
refPose = garagePath.pose;
xRef = refPose(:,1)';
yRef = refPose(:,2)';
yawRef = refPose(:,3)';
yaw_rate_pose = garagePath.yawRate;
tRef = garagePath.tRef;
md = garagePath.md;
sim_time = tRef(end);
Vx = garagePath.speed(1);
V_init = Vx;
V_command = 15;
X_o = xRef(1);
Y_o = yRef(1);
psi_o = deg2rad(yawRef(1));
Ts = 0.1;
PredictionHorizon = 10;
u_min = -0.5;
u_max = 0.5;
Radius = inf(size(md.signals.values));
turning = md.signals.values ~= 0;
Radius(turning) = abs(1./md.signals.values(turning));
% These values match the archived lane-keeping block exactly, including Cr.
% The rear stiffness is unusually large and has no calibration evidence.
m = 1140;
Iz = 1436.24;
lf = 1.165;
lr = 1.165;
Cf = 155494.663;
Cr = 1554494.663;
