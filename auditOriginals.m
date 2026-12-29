function report = auditOriginals()
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%AUDITORIGINALS Run short smoke tests on historical SLX files, one at a time.
% Run in a fresh session on a trusted checkout. This may generate caches.
% A completed simulation says nothing about whether the original logic is correct.
root = fileparts(mfilename('fullpath'));
files = [dir(fullfile(root,'automotive','**','*.slx')); ...
         dir(fullfile(root,'modeling','**','*.slx'))];
files = files(~startsWith({files.name},'Garage_'));
report = repmat(struct('file','','status','','details',''),numel(files),1);
for k = 1:numel(files)
    item = files(k);
    report(k).file = fullfile(item.folder(numel(root)+2:end),item.name);
    try
        report(k).status = smokeTest(item);
    catch err
        report(k).status = 'ERROR';
        report(k).details = regexprep(err.message,'\s+',' ');
    end
end
for k = 1:numel(report)
    details = report(k).details;
    fprintf('%02d %s %s %.180s\n',k,report(k).status,report(k).file,details);
end
end

function status = smokeTest(file)
[~,name] = fileparts(file.name);
if bdIsLoaded(name)
    status = 'ALREADY_OPEN';
    return
end
old = pwd;
restore = onCleanup(@() cd(old)); %#ok<NASGU>
cd(file.folder);
load_system(fullfile(file.folder,file.name));
cleanup = onCleanup(@() close_system(name,0)); %#ok<NASGU>
if isempty(find_system(name,'SearchDepth',1,'Type','Block'))
    status = 'EMPTY';
    return
end
in = Simulink.SimulationInput(name);
if strcmp(name,'Highway_Assist')
    Highway_Assist_init
    in = in.setVariable('md',md).setVariable('V_init',V_init);
    in = in.setVariable('Cf',Cf).setVariable('Cr',Cr).setVariable('Ts',Ts);
    in = in.setVariable('lf',lf).setVariable('lr',lr);
    in = in.setVariable('m',m).setVariable('Iz',Iz);
end
in = in.setModelParameter('StopTime','0.1');
out = sim(in);
if ~isempty(out.ErrorMessage)
    error('Garage:Simulation','%s',out.ErrorMessage);
end
status = 'RAN';
end
