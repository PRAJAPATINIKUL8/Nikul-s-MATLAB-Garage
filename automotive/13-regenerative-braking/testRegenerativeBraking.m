function testRegenerativeBraking()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% Noninteractive regression against independently calculated braking work.
[m,r] = regenerativeBraking(false);
ref = readtable(fullfile(fileparts(mfilename('fullpath')),'reference.csv'));
assert(isequal(m.CaseName,string(ref.CaseName)) && isequal(m.Policy,string(ref.Policy)))
assert(all(abs(m{:,3:8}-ref{:,3:8})<1e-6,'all'))
initial = [0.60 0.60 0.9985 0.9985];
for i = 1:4
    q = r{i};
    assert(height(q)==340 && all(isfinite(q{:,:}),'all'))
    assert(isequal(q(:,1:3),r{1}(:,1:3)))
    assert(all(q{:,3:8}>=-1e-8,'all'))
    v = q.Speed_m_s;
    assert(all(q.Regen_W<=3400*v.*min(1,v/4)+1e-7))
    assert(all(q.Stored_W<=36000+1e-7))
    assert(all(diff(q.SOC)>=-1e-12) && all(q.SOC<=1+1e-12))
    assert(max(abs((q.SOC-initial(i))*60000-q.Recovered_Wh))<1e-8)
    assert(max(abs(q.Stored_W-0.82*q.Regen_W))<1e-7)
    assert(max(abs(q.Demand_W-q.Friction_W-q.Regen_W))<1e-7)
    assert(max(abs(q.Demand_W-q.Friction_W-q.Loss_W-q.Stored_W))<1e-7)
    holdSpeed = (q.End_s>4 & q.End_s<=6) | (q.End_s>9 & q.End_s<=11);
    assert(all(q{holdSpeed,3:7}==0,'all'))
    if mod(i,2), assert(all(q.Regen_W==0)), end
end
assert(all(abs(m.KineticDrop_Wh-225)<1e-8))
assert(abs(m.Recovered_Wh(4)-90)<1e-8 && m.Recovered_Wh(2)>90)
assert(max(r{4}.Regen_W(r{4}.End_s>14))<1e-7)
[~,full] = regenerativeBraking(false,[1 1]);
assert(isequal(full{1},full{2}))
[~,off] = regenerativeBraking(false,[0 0],0);
assert(isequal(off{1},off{2}))
disp('Regenerative braking regression passed.')
end
