function results = runGarage(showPlots)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%RUNGARAGE Check every MATLAB example without opening the historical models.
if nargin < 1, showPlots = false; end
root = fileparts(mfilename('fullpath'));
oldPath = path;
cleanup = onCleanup(@() path(oldPath)); %#ok<NASGU>
cases = garageCases();
for k = 1:numel(cases)
    addpath(fullfile(root,cases(k).folder));
end
addpath(fullfile(root,'automotive','03-highway-assist','highway'));
addpath(fullfile(root,'studies','motor-energy'),fullfile(root,'studies','ev-battery'));
addpath(fullfile(root,'tests'));
samples = 0;
for k = 1:numel(cases)
    c = cases(k);
    state = 0;
    observed = zeros(size(c.expected));
    f = str2func(c.name);
    out = cell(1,numel(c.outputs));
    for n = 1:size(c.u,1)
        args = num2cell(c.u(n,:));
        if c.feedback > 0, args{end+1} = state; end
        [out{:}] = f(args{:});
        observed(n,:) = [out{:}];
        if c.feedback > 0, state = observed(n,c.feedback); end
    end
    assert(all(abs(observed(:)-c.expected(:)) < 1e-9), ...
        'Garage:Mismatch','Unexpected output from %s.',c.name);
    results.(c.name) = observed;
    samples = samples + size(c.u,1);
    fprintf('PASS  %-20s  %3d samples\n',c.name,size(c.u,1));
end
results.motor = motor_energy_efficiency_nikul();
results.battery = batterySOC();
results.lane = laneChange();
checkGarage(results);
results.samples = samples;
fprintf('PASS  %d controller samples, energy, charge, path and edge checks\n',samples);
fprintf('Motor %.6f kJ | Final charge %.8f %% | Lane RMS %.6f m\n', ...
    results.motor.energyKJ,results.battery.exactPct(end),results.lane.rmseM);
fprintf('Max error in percentage points (Euler, Heun, RK4, ode45)\n');
fprintf('%.10g  ',results.battery.maxErrorPP);
fprintf('\n');
if showPlots
    motor_energy_efficiency_nikul();
    batterySOC();
    laneChange();
end
end
