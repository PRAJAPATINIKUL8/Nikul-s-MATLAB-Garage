function pathData = highwayReference(samples, actorID)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%HIGHWAYREFERENCE Convert drivingScenario sensor frames into aligned samples.
% Call with no arguments for a toolbox-free 10 s lane-change reference.
if nargin == 0
    t = (0:0.1:10)';
    speed = 20*ones(size(t));
    x = speed.*t;
    u = min(1,max(0,(x-25)/100));
    y = -1.8 + 3.6*u.^3.*(10-15*u+6*u.^2);
    slope = (3.6/100)*30*u.^2.*(1-u).^2;
    heading = atan(slope);
    rate = speed.*((3.6/100^2)*60*u.*(1-u).*(1-2*u))./(1+slope.^2).^(3/2);
else
    if nargin < 2, actorID = 1; end
    if ~isstruct(samples) || numel(samples) < 2 || ~all(isfield(samples,{'Time','ActorPoses'}))
        error('Garage:Frames','Supply the first output of scenario1, scenario2 or scenario3.');
    end
    n = numel(samples);
    t = zeros(n,1); x = t; y = t; heading = t; speed = t; rate = t;
    for k = 1:n
        poses = samples(k).ActorPoses;
        match = find([poses.ActorID] == actorID);
        if numel(match) ~= 1
            error('Garage:Actor','Expected one pose for the requested actor in each frame.');
        end
        p = poses(match);
        t(k) = samples(k).Time;
        x(k) = p.Position(1);
        y(k) = p.Position(2);
        heading(k) = deg2rad(p.Yaw);
        speed(k) = hypot(p.Velocity(1),p.Velocity(2));
        rate(k) = deg2rad(p.AngularVelocity(3));
    end
    t = t-t(1);
end
pathData.md = get_curvature(speed,rate,t);
pathData.tRef = t;
pathData.pose = [x y rad2deg(heading)];
pathData.speed = speed;
pathData.yawRate = rate;
end
