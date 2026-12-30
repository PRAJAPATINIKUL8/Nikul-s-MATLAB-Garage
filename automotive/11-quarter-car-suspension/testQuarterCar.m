function testQuarterCar()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% Noninteractive regression against independently integrated Python results.
[m,runs] = quarterCar(false);
ref = readtable(fullfile(fileparts(mfilename('fullpath')),'reference.csv'));
assert(isequal(m.Road,string(ref.Road)) && isequal(m.Damper,string(ref.Damper)))
assert(all(abs(m.BodyRMS_m_s2-ref.BodyRMS_m_s2) < 0.0001))
assert(all(abs(m.PeakTravel_mm-ref.PeakTravel_mm) < 0.01))
for i = 1:4
    q = runs{i};
    assert(height(q)==6001 && all(isfinite(q{:,:}),'all'))
    assert(isequal(q.Road_m,runs{2*ceil(i/2)}.Road_m))
    c = q.C_Ns_m;
    if mod(i,2)
        assert(all(c==1500))
    else
        assert(min(c)==500 && max(c)==3500 && c(1)==500)
    end
    dv = q.Body_m_s-q.Wheel_m_s;
    fd = -300*q.Body_m_s2-18000*(q.Body_m-q.Wheel_m);
    assert(max(abs(fd-c.*dv)) < 1e-8 && all(fd.*dv >= -1e-9))
    residual = 300*q.Body_m_s2+40*q.Wheel_m_s2-190000*(q.Road_m-q.Wheel_m);
    assert(max(abs(residual)) < 1e-8)
end
[flat,z] = quarterCar(false,0);
assert(all(flat{:,3:4}==0,'all'))
for i = 1:4
    assert(all(z{i}{:,2:9}==0,'all'))
end
disp('Quarter-car regression passed.')
end
