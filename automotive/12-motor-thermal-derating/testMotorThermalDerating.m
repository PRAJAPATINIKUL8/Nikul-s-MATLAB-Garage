function testMotorThermalDerating()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% Run without graphics, file writes or toolboxes.
[m,r] = motorThermalDerating(false);
ref = readtable(fullfile(fileparts(mfilename('fullpath')),'reference.csv'));
assert(isequal(m.Climb,string(ref.Climb)) && isequal(m.Policy,string(ref.Policy)))
assert(all(abs(m{:,3:6}-ref{:,3:6}) < 1e-6,'all'))
assert(isequal(r{1},r{2}))  % standard climb stays below onset
assert(m.PeakWinding_C(4)<m.PeakWinding_C(3) && m.MeanUnmet_Nm(4)>0)
for i = 1:4
    q = r{i};
    a = r{2*ceil(i/2)-1};
    assert(isequal(q(:,1:3),a(:,1:3)))
    assert(height(q)==2401 && all(isfinite(q{:,:}),'all'))
    assert(all(diff(q.Time_s)==0.25) && q.Time_s(end)==600)
    z = q.Delivered_Nm;
    assert(all(z>=0 & z<=q.Request_Nm) && all(q.Copper_W>=0))
    if mod(i,2)
        assert(isequal(z,q.Request_Nm))
    else
        fraction = interp1([0 125 160 300],[1 1 0 0],q.Winding_C);
        assert(max(abs(z-q.Request_Nm.*fraction))<1e-9)
    end
    % Internal heat transfer cancels in the combined energy balance [J].
    stored = 6000*diff(q.Winding_C)+24000*diff(q.Housing_C);
    net = q.Copper_W+400-100*(q.Housing_C-q.Coolant_C);
    assert(max(abs(stored-0.25*net(1:end-1)))<1e-7)
    assert(abs(m.Unmet_Nms(i)-600*m.MeanUnmet_Nm(i))<1e-7)
end
[~,edge] = motorThermalDerating(false,[0 45 65; 240 65 160]);
assert(all(edge{2}.Delivered_Nm==0) && all(edge{2}.Copper_W==0))
assert(edge{4}.Delivered_Nm(1)==0 && edge{4}.Delivered_Nm(2)==0 && edge{4}.Delivered_Nm(3)>0)
[~,at] = motorThermalDerating(false,[180 45 125; 240 65 170]);
assert(at{2}.Delivered_Nm(1)==180 && at{4}.Delivered_Nm(1)==0)
disp('Motor thermal derating regression passed.')
end
