function verifyModels()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%VERIFYMODELS Simulate each distributed SLX and compare all output samples.
root = fileparts(mfilename('fullpath'));
cases = garageCases();
for k = 1:numel(cases)
    checkOne(root,cases(k));
end
fprintf('Verified %d distributed models.\n',numel(cases));
end

function checkOne(root,c)
model = ['Garage_' c.name];
assert(~bdIsLoaded(model),'Close %s before running the checks.',model);
folder = fullfile(root,c.folder);
file = fullfile(folder,[model '.slx']);
load_system(file);
cleanup = onCleanup(@() close_system(model,0)); %#ok<NASGU>
config = get_param([model '/Controller'],'MATLABFunctionConfiguration');
source = fileread(fullfile(folder,[c.name '.m']));
assert(strcmp(strtrim(erase(config.FunctionScript,char(13))),strtrim(erase(source,char(13)))), ...
    'Embedded controller and source differ in %s.',model);
out = sim(model);
time = (0:size(c.u,1)-1)'*c.dt;
assert(isequal(size(out.tout),size(time)) && all(abs(out.tout-time)<1e-9));
for j = 1:numel(c.outputs)
    trace = out.get(['log' c.outputs{j}]);
    assert(numel(trace)==size(c.expected,1) && ...
        all(abs(double(trace(:))-c.expected(:,j))<1e-9), ...
        'Mismatch in %s, output %s.',model,c.outputs{j});
end
fprintf('PASS %s\n',model);
end
