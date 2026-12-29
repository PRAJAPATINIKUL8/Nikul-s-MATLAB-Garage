function [file,out] = rebuildHighway()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%REBUILDHIGHWAY Repair the lateral-error calculation on a copy of the MPC model.
% Requires the original Highway_Assist.slx, Simulink, Stateflow and MPC.
here = fileparts(mfilename('fullpath'));
base = fullfile(here,'..','..','..','build');
if ~isfolder(base), mkdir(base); end
folder = tempname(base);
mkdir(folder);
name = 'Garage_HighwayMPC';
assert(~bdIsLoaded(name),'Close %s before rebuilding it.',name);
file = fullfile(folder,[name '.slx']);
copyfile(fullfile(here,'Highway_Assist.slx'),file);
load_system(file);
cleanup = onCleanup(@() close_system(name,0)); %#ok<NASGU>
Highway_Assist_init
workspace = get_param(name,'ModelWorkspace');
parameters = struct('md',md,'Ts',Ts,'V_init',V_init,'m',m,'Iz',Iz, ...
    'lf',lf,'lr',lr,'Cf',Cf,'Cr',Cr);
fields = fieldnames(parameters);
for k = 1:numel(fields)
    assignin(workspace,fields{k},parameters.(fields{k}));
end
sensor = [name '/Sensor inputs/Lateral control sensor inputs'];
preview = Simulink.Mask.get([sensor '/Subsystem']);
% Resolve the edited parameters from this model, independent of the base workspace.
preview.Initialization = 'data = mpc_previewer_maskinit(signal,ts);';
plant = [sensor '/sensor dynamics'];
delete_line(plant,'Mux/1','Integrator1/1');
% Small-angle road coordinates. The Mux carries [vy, yaw error, vx].
add_block('simulink/User-Defined Functions/Fcn',[plant '/Lateral error rate'], ...
    'Expr','u(1)+u(2)*u(3)','Position',[790 245 945 285]);
wire = add_line(plant,'Mux/1','Lateral error rate/1','autorouting','on');
set_param(wire,'Name','vehicle_states');
wire = add_line(plant,'Lateral error rate/1','Integrator1/1','autorouting','on');
set_param(wire,'Name','e1_dot');
% Use the previous hands-on status to form the next attention sample.
% The direct connection creates a cycle through the two If Action branches.
delete_line(name,'From13/1','Sensor inputs/6');
set_param([name '/From13'],'Position',[-830 1187 -750 1223]);
add_block('simulink/Discrete/Unit Delay',[name '/Previous hands on'], ...
    'InitialCondition','0','SampleTime','0.1','Position',[-690 1185 -640 1225]);
add_line(name,'From13/1','Previous hands on/1','autorouting','on');
add_line(name,'Previous hands on/1','Sensor inputs/6','autorouting','on');
% Exercise the chart with an explicit request and a later turn indication.
% Replace legacy Signal Builder sources on this copy only.
inputs = [name '/Input layer'];
testSource(inputs,'Signal Builder',[20 20],[]);
testSource(inputs,'manual_steering',0,[]);
testSource(inputs,'sensor fault status',0,[]);
testSource(inputs,'HA enable',1,0.3);
testSource(inputs,'turn_signal',1,8.5);
testSource(inputs,'lane_confidence_signal',1,[]);
testSource(inputs,'driver hands on',1,[]);
testSource(inputs,'EH_zones',[0 0],[]);
% The original AND combined mutually exclusive action outputs. Select
% steering contact only if hands are required, then check driver attention.
sensors = [name '/Sensor inputs'];
actions = find_system(sensors,'SearchDepth',1,'Regexp','on', ...
    'BlockType','SubSystem','Name','^If Action');
assert(numel(actions)==2,'Expected two attention branches.');
for k = 1:2, detach(actions{k}); end
detach([sensors '/If']);
detach([sensors '/AND']);
add_block('simulink/Sources/Constant',[sensors '/No contact required'], ...
    'Value','1','Position',[1190 560 1220 590]);
add_block('simulink/Signal Routing/Switch',[sensors '/Contact check'], ...
    'Criteria','u2 ~= 0','Position',[1320 425 1370 495]);
add_block('simulink/Logic and Bit Operations/Logical Operator',[sensors '/Driver ready'], ...
    'Operator','AND','Inputs','2','Position',[1460 440 1500 480]);
connect(sensors,'driver_steering_handson/1','Contact check/1');
connect(sensors,'Hands_on_flag/1','Contact check/2');
connect(sensors,'No contact required/1','Contact check/3');
connect(sensors,'Contact check/1','Driver ready/1');
connect(sensors,'driver_state_monitor/1','Driver ready/2');
connect(sensors,'Driver ready/1','driver_attention/1');
% Keep unused requests observable without leaving unmatched routing tags.
for id = [2 3 4 7 19 20]
    target = [name '/Goto' num2str(id)];
    label = get_param(target,'GotoTag');
    location = get_param(target,'Position');
    ph = get_param(target,'PortHandles');
    source = get_param(get_param(ph.Inport,'Line'),'SrcPortHandle');
    delete_line(get_param(ph.Inport,'Line'));
    delete_block(target);
    h = add_block('simulink/Sinks/To Workspace',[name '/' label ' log'], ...
        'Position',location,'VariableName',['monitor_' label], ...
        'SaveFormat','Timeseries','ShowName','off');
    ports = get_param(h,'PortHandles');
    add_line(name,source,ports.Inport,'autorouting','on');
end
% Retain actual sample times while the MPC subsystem is enabled.
mpc = [name '/Controller/MPC Lateral control/MPC'];
set_param([mpc '/To Workspace'],'SaveFormat','Timeseries');
set_param([mpc '/To Workspace1'],'SaveFormat','Timeseries');
note = Simulink.Annotation(plant,'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
note.Position = [290 480];
set_param(name,'StopTime',num2str(sim_time),'ReturnWorkspaceOutputs','on', ...
    'SaveTime','on','TimeSaveName','tout');
save_system(name,file);
close_system(name,0);
load_system(file);
out = sim(name);
assert(abs(out.tout(end)-sim_time) < 1e-8,'Simulation stopped early.');
active = out.yout{1}.Values;
assert(any(active.Data(:)) && active.Data(end)==0,'Check assist entry and exit.');
assert(~isempty(out.cross_track) && all(isfinite(out.cross_track.Data(:))), ...
    'Missing or invalid lateral measurements.');
fprintf('MPC replay reached %.2f s with %d active lateral samples.\n', ...
    out.tout(end),numel(out.cross_track.Data));
end

function connect(parent,src,dst)
add_line(parent,src,dst,'autorouting','on');
end

function detach(block)
% Remove attached lines by port before deleting an obsolete block.
lines = get_param(block,'LineHandles');
names = fieldnames(lines);
for k = 1:numel(names)
    handles = lines.(names{k});
    for h = handles(:)'
        if h ~= -1, delete_line(h); end
    end
end
delete_block(block);
end

function testSource(parent,label,values,at)
block = [parent '/' label];
pos = get_param(block,'Position');
ph = get_param(block,'PortHandles');
dest = zeros(size(ph.Outport));
for k = 1:numel(dest)
    dest(k) = get_param(get_param(ph.Outport(k),'Line'),'DstPortHandle');
end
detach(block);
for k = 1:numel(values)
    new = [block ' ' num2str(k)];
    y = pos(2)+(k-1)*38;
    rect = [pos(1) y pos(1)+40 y+27];
    if isempty(at)
        h = add_block('simulink/Sources/Constant',new,'Position',rect, ...
            'Value',num2str(values(k)),'ShowName','off');
    else
        h = add_block('simulink/Sources/Step',new,'Position',rect, ...
            'Time',num2str(at),'Before','0','After',num2str(values(k)), ...
            'SampleTime','0.1');
    end
    ports = get_param(h,'PortHandles');
    add_line(parent,ports.Outport,dest(k),'autorouting','on');
end
end
