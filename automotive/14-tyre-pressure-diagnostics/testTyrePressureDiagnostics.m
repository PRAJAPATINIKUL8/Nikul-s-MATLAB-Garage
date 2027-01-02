function testTyrePressureDiagnostics()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% Noninteractive regression against independently calculated event times.
[m,r] = tyrePressureDiagnostics(false);
ref = readtable(fullfile(fileparts(mfilename('fullpath')),'reference.csv'));
assert(isequal(m.Scenario,string(ref.Scenario)) && isequal(m.Method,string(ref.Method)))
assert(isequaln(m{:,3:5},ref{:,3:5}))
assert(isequal(r{1}(1:577,:),r{2}(1:577,:)))
for j = 1:2
    q = r{j};
    assert(height(q)==865 && all(diff(q.Time_min)==5))
    assert(all(q.Abs_kPa>0) && all(q.Temp_C>-273.15))
    assert(all(isfinite(q{:,1:6}),'all'))
    assert(all(diff(q.TrueLoss_kPa)>=0))
    assert(max(abs((331.325-q.CompLoss_kPa).*(q.Temp_C+273.15) ...
        -q.Abs_kPa*293.15))<1e-8)
    for k = 1:2
        loss = q{:,3+k};
        alarm = q{:,6+k};
        rise = alarm & ~[false;alarm(1:end-1)];
        ready = movsum(double(loss>=12),[2 0])==3;
        assert(all(ready(rise)) && all(alarm(ready)))
        assert(~any(alarm(loss<=8)))
        assert(loss(265)>12 && ~alarm(265)) % one-sample disturbance
    end
end
assert(~any(r{1}.CompAlarm) && r{2}.CompAlarm(end))
assert(m.Delay_min(4)<m.Delay_min(3))
[~,ideal] = tyrePressureDiagnostics(false,1,0);
for j = 1:2
    assert(max(abs(ideal{j}.CompLoss_kPa-ideal{j}.TrueLoss_kPa))<1e-9)
end
[small,slow] = tyrePressureDiagnostics(false,0.2);
assert(isnan(small.Delay_min(4)) && ~any(slow{2}.CompAlarm))
disp('Tyre pressure diagnostics regression passed.')
end
