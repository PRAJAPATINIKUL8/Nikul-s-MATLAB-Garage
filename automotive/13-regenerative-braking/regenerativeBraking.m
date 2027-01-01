function [metrics,runs] = regenerativeBraking(showResults,startSOC,limit_kW)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% REGENERATIVEBRAKING Allocate braking work between generator and friction.
% regenerativeBraking() plots the comparison and writes brakingMetrics.csv.
% regenerativeBraking(false) returns tables without graphics or file writes.
% Optional inputs: two initial SOC fractions and a battery power cap [kW].
if nargin < 1, showResults = true; end
if nargin < 2, startSOC = [0.60 0.9985]; end
if nargin < 3, limit_kW = 36; end
validateattributes(startSOC,{'double'},{'real','finite','numel',2,'>=',0,'<=',1})
validateattributes(limit_kW,{'double'},{'real','finite','scalar','nonnegative'})

p.mass = 1800;            % vehicle mass [kg]
p.capacity = 60000*3600;  % usable battery energy [J]
p.eta = 0.82;             % wheel-to-storage efficiency [-]
p.force = 3400;           % maximum regenerative force [N]
p.fade = 4;               % linear fade below this speed [m/s]
p.limit = limit_kW*1000;  % stored power limit [W]
p.dt = 0.05;              % interval duration [s]
t = (0:340)'*p.dt;
v = interp1([0 4 6 9 11 17],[30 22 22 12 12 0],t,'linear'); % m/s
CaseName = ["Standard"; "Standard"; "NearFull"; "NearFull"];
Policy = ["Friction"; "Blended"; "Friction"; "Blended"];
runs = cell(4,1);
values = zeros(4,6);
for i = 1:4
    soc = startSOC(ceil(i/2));
    q = allocate(t,v,p,soc,mod(i,2)==0);
    runs{i} = q;
    % Independent endpoint check against the three energy destinations.
    drop = 0.5*p.mass*(v(1)^2-v(end)^2)/3600;
    destinations = sum([q.Stored_W q.Loss_W q.Friction_W],1)*p.dt/3600;
    assert(abs(drop-sum(destinations))<1e-8,'Energy imbalance in Wh')
    values(i,:) = [drop destinations max(q.Friction_W)/1000 q.SOC(end)*100];
end
metrics = [table(CaseName,Policy),array2table(values,'VariableNames', ...
    {'KineticDrop_Wh','Recovered_Wh','Loss_Wh','Friction_Wh', ...
    'PeakFriction_kW','FinalSOC_pct'})];
if showResults
    disp(metrics)
    writetable(metrics,'brakingMetrics.csv')
    plotRuns(runs)
end
end

function q = allocate(t,v,p,soc,blend)
% Positive power means braking. Each row describes the interval ending at End_s.
End_s = t(2:end);
Speed_m_s = (v(1:end-1)+v(2:end))/2;
Demand_W = 0.5*p.mass*(v(1:end-1).^2-v(2:end).^2)/p.dt;
Regen_W = zeros(size(End_s));
room = (1-soc)*p.capacity;
for k = 1:numel(End_s)
    if blend && room>0
        speed = Speed_m_s(k);
        wheelCap = p.force*speed*min(1,speed/p.fade);
        batteryCap = min(p.limit,room/p.dt)/p.eta;
        Regen_W(k) = min([Demand_W(k),wheelCap,batteryCap]);
        room = max(0,room-p.eta*Regen_W(k)*p.dt);
    end
end
Stored_W = p.eta*Regen_W;
Loss_W = Regen_W-Stored_W;
Friction_W = Demand_W-Regen_W;
Recovered_Wh = cumsum(Stored_W)*p.dt/3600;
SOC = soc+Recovered_Wh*3600/p.capacity;
q = table(End_s,Speed_m_s,Demand_W,Regen_W,Friction_W,Stored_W, ...
    Loss_W,Recovered_Wh,SOC);
end

function plotRuns(r)
fig = figure('Color','w','Name','Regenerative brake blending', ...
    'Position',[60 60 1050 670]);
ax = axes('Parent',fig,'Position',[0.1 0.59 0.85 0.33]);
t = [0;r{1}.End_s];
plot(ax,t,[0;r{2}.Recovered_Wh],'-',t,[0;r{4}.Recovered_Wh],'--', ...
    'LineWidth',1.8)
ylabel(ax,'Energy stored (Wh)')
title(ax,'Three decelerations')
legend(ax,{'Standard','Near full'},'Location','northwest')
grid(ax,'on')
xlim(ax,[0 t(end)])
ax = axes('Parent',fig,'Position',[0.1 0.17 0.85 0.30]);
power = [r{1}.Friction_W r{2}.Friction_W r{4}.Friction_W]/1000;
lines = stairs(ax,t,[power;power(end,:)],'LineWidth',1.6);
lines(3).LineStyle = '--';
legend(ax,{'Friction only','Standard blend','Near-full blend'},'Location','northeast')
ylabel(ax,'Friction power (kW)')
xlabel(ax,'Time (s)')
grid(ax,'on')
xlim(ax,[0 t(end)])
annotation(fig,'textbox',[0.01 0.01 0.98 0.075],'EdgeColor','none', ...
    'HorizontalAlignment','center','FontSize',10,'String', ...
    'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
end
