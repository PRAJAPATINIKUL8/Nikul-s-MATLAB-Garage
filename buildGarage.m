function outputDir = buildGarage(selection)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%BUILDGARAGE Build and simulate self-contained Simulink test benches.
% buildGarage builds all. buildGarage('wheelSpeed') builds one.
% Every invocation writes a fresh directory. Originals are never loaded.
if nargin < 1, selection = 'all'; end
cases = garageCases();
if ~strcmp(selection,'all')
    cases = cases(strcmp(selection,{cases.name}));
    assert(~isempty(cases),'Unknown function. See garageCases.m for names.');
end
root = fileparts(mfilename('fullpath'));
buildRoot = fullfile(root,'build');
if ~isfolder(buildRoot), mkdir(buildRoot); end
outputDir = tempname(buildRoot);
mkdir(outputDir);
before = path;
restore = onCleanup(@() path(before)); %#ok<NASGU>
addpath(outputDir);
load_system('simulink');
for k = 1:numel(cases)
    buildOne(cases(k),root,outputDir);
end
fprintf('Verified %d models in %s\n',numel(cases),outputDir);
end

function buildOne(c,root,outputDir)
model = ['Garage_' c.name];
assert(~bdIsLoaded(model),'Close %s before rebuilding it.',model);
new_system(model);
cleanup = onCleanup(@() close_system(model,0)); %#ok<NASGU>
step = num2str(c.dt,15);
time = (0:size(c.u,1)-1)'*c.dt;
set_param(model,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep',step,'StartTime','0','StopTime',num2str(time(end),15), ...
    'ReturnWorkspaceOutputs','on','SaveTime','on','TimeSaveName','tout');
nIn = numel(c.inputs);
nOut = numel(c.outputs);
height = max([nIn+(c.feedback>0) nOut 2])*75;
block = [model '/Controller'];
add_block('simulink/User-Defined Functions/MATLAB Function',block, ...
    'Position',[315 70 550 70+height]);
config = get_param(block,'MATLABFunctionConfiguration');
config.FunctionScript = fileread(fullfile(root,c.folder,[c.name '.m']));
% A model workspace keeps the input signals inside the saved file.
ws = get_param(model,'ModelWorkspace');
for i = 1:nIn
    name = c.inputs{i};
    variable = ['stim' name];
    assignin(ws,variable,[time c.u(:,i)]);
    y = 52+round(i*height/(nIn+(c.feedback>0)+1));
    add_block('simulink/Sources/From Workspace',[model '/' name], ...
        'Position',[45 y 205 y+36],'VariableName',variable, ...
        'SampleTime',step,'Interpolate','off','ZeroCross','off','OutputAfterFinalValue','Holding final value');
    wire = add_line(model,[name '/1'],sprintf('Controller/%d',i),'autorouting','on');
    set_param(wire,'Name',name);
end
for j = 1:nOut
    name = c.outputs{j};
    y = 52+round(j*height/(nOut+1));
    add_block('simulink/Sinks/To Workspace',[model '/' name], ...
        'Position',[710 y 855 y+36],'VariableName',['log' name], ...
        'SaveFormat','Array','MaxDataPoints','inf','SampleTime','-1');
    wire = add_line(model,sprintf('Controller/%d',j),[name '/1'],'autorouting','on');
    set_param(wire,'Name',name);
end
if c.feedback > 0
    add_block('simulink/Discrete/Unit Delay',[model '/Memory'], ...
        'Position',[410 height+130 460 height+170],'Orientation','left', ...
        'InitialCondition','0','SampleTime',step);
    add_line(model,sprintf('Controller/%d',c.feedback),'Memory/1','autorouting','on');
    add_line(model,'Memory/1',sprintf('Controller/%d',nIn+1),'autorouting','on');
end
note = Simulink.Annotation(model,'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
note.Position = [45 height+220];
file = fullfile(outputDir,[model '.slx']);
save_system(model,file);
close_system(model,0);
load_system(file);
out = sim(model);
assert(isequal(size(out.tout),size(time)) && all(abs(out.tout-time)<1e-9), ...
    'Unexpected sample times in %s.',model);
for j = 1:nOut
    logged = out.get(['log' c.outputs{j}]);
    assert(numel(logged)==size(c.expected,1) && ...
        all(abs(double(logged(:))-c.expected(:,j))<1e-9), ...
        'Mismatch in %s, output %s.',model,c.outputs{j});
end
fprintf('PASS  %s  (%d samples)\n',model,numel(time));
end
