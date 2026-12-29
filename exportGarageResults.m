function folder = exportGarageResults()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%EXPORTGARAGERESULTS Save fresh MATLAB traces without replacing published data.
root = fileparts(mfilename('fullpath'));
r = runGarage(false);
base = fullfile(root,'build');
if ~isfolder(base), mkdir(base); end
folder = tempname(base);
mkdir(folder);
cases = garageCases();
for k = 1:numel(cases)
    c = cases(k);
    t = (0:size(c.u,1)-1)'*c.dt;
    data = array2table([t c.u r.(c.name)], ...
        'VariableNames',[{'time_s'} c.inputs c.outputs]);
    writetable(data,fullfile(folder,[c.name '.csv']));
end
b = r.battery;
data = array2table([b.timeS b.currentA b.exactPct b.socPct], ...
    'VariableNames',{'time_s','current_A','exact_pct','Euler_pct','Heun_pct','RK4_pct','ode45_pct'});
writetable(data,fullfile(folder,'batterySOC.csv'));
m = r.motor;
data = array2table([m.timeS m.powerKW m.cumulativeKJ], ...
    'VariableNames',{'time_s','power_kW','energy_kJ'});
writetable(data,fullfile(folder,'motorEnergy.csv'));
a = r.lane;
data = array2table([a.timeS a.xM a.referenceM a.yM a.offsetM a.headingRad a.steerRad a.baselineM], ...
    'VariableNames',{'time_s','x_m','reference_m','y_m','offset_m','heading_rad','steer_rad','straight_offset_m'});
writetable(data,fullfile(folder,'laneChange.csv'));
fprintf('Wrote %d MATLAB traces.\n',numel(cases)+3);
end
