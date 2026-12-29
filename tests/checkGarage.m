function checkGarage(r)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%CHECKGARAGE Independent analytical, boundary and invalid-input checks.
assert(r.motor.energyKJ == 107 && r.motor.leftKJ == 107);
assert(abs(r.motor.energyKWh-107/3600) < 1e-12);
motor = motor_energy_efficiency_nikul([0 1 4],[0;2;8],false);
assert(motor.leftKJ == 6 && motor.energyKJ == 16 && motor.trapzKJ == 16);
regen = motor_energy_efficiency_nikul([0 3],[-1 -3],false);
assert(regen.energyKJ == -6);
mustFail(@() motor_energy_efficiency_nikul([0 0],[1 2],false),'Garage:TimeGrid');
mustFail(@() motor_energy_efficiency_nikul([0 1],[1 2 3],false),'Garage:TimeGrid');

b = r.battery;
assert(b.timeS(end) == 600 && all(b.socPct(1,:) == 80));
assert(any(b.currentA<0) && all(b.socPct(:)>0 & b.socPct(:)<100));
assert(b.maxErrorPP(4) < 1e-6 && b.maxErrorPP(3) < 0.001);
assert(b.maxErrorPP(1) > b.maxErrorPP(2) && b.maxErrorPP(2) > b.maxErrorPP(3));
fine = batterySOC(7.5,false);
assert(all(fine.maxErrorPP(1:3) < b.maxErrorPP(1:3)));
partial = batterySOC(17,false);
assert(partial.timeS(end)==600 && diff(partial.timeS(end-1:end)) == 5);
assert(abs(partial.exactPct(end) - b.exactPct(end)) < 1e-10);

assert(all(diff(r.lane.xM)>0) && max(abs(r.lane.steerRad)) <= 0.5);
assert(r.lane.rmseM < 0.10 && r.lane.rmseM < r.lane.baselineRmseM);
assert(abs(r.lane.offsetM(end)) < 0.01);
md = get_curvature([10 20 10],[1 0 -2],[0 1 2]);
assert(isequal(md.signals.values,[0.1;0;-0.2]));
mustFail(@() get_curvature(10,[0 1],[0 0]),'Garage:CurvatureGrid');
p = struct('ActorID',2,'Position',[3 -1.8 0],'Yaw',90, ...
    'AngularVelocity',[0 0 90],'Velocity',[3 4 0]);
other = p; other.ActorID = 1;
frames(1) = struct('Time',5,'ActorPoses',[other p]);
p.Position(1) = 4;
frames(2) = struct('Time',5.5,'ActorPoses',[p other]);
ref = highwayReference(frames,2);
assert(isequal(ref.tRef,[0;0.5]) && isequal(ref.pose(:,1),[3;4]));
assert(all(abs(ref.md.signals.values-pi/10)<1e-12));
mustFail(@() highwayReference(frames,3),'Garage:Actor');
Highway_Assist_init
assert(numel(tRef)==101 && sim_time==10 && md.signals.values(1)==0);
assert(isinf(Radius(1)) && V_init==20);

[speed,valid,count] = wheelSpeed(NaN,Inf,30,40,1,1,1,1);
assert(speed==35 && valid==1 && count==2);
[speed,valid] = wheelSpeed(0,0,-1,50,1,1,1,0);
assert(speed==0 && valid==1);
assert(clusterSpeed(NaN,1,70)==70);
assert(cruiseControl(1,1,0,50,0,2)==1);
assert(wiperControl(3,1,7)==0);
assert(abs(vehicleStep(400,10)-10)<1e-12);
end

function mustFail(f,id)
try
    f();
catch err
    assert(strcmp(err.identifier,id),'Unexpected error: %s',err.message);
    return
end
error('Garage:NoError','Expected error %s.',id);
end
