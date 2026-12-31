function [metrics,runs] = motorThermalDerating(showResults,climbs)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% MOTORTHERMALDERATING Compare torque policies on two synthetic hill loads.
% motorThermalDerating() writes metrics.csv and plots the two climbs.
% motorThermalDerating(false) returns tables without graphics or disk writes.
% Optional rows [shaft request (N m), coolant (deg C), initial motor (deg C)].
if nargin < 1, showResults = true; end
if nargin < 2, climbs = [180 45 65; 240 65 95]; end
validateattributes(climbs,{'double'},{'size',[2 3],'finite','real'})
assert(all(climbs(:,1)>=0 & climbs(:,1)<=240),'Use 0 to 240 N m.')
assert(all(climbs(:,2:3)>=0 & climbs(:,2:3)<=180,'all'), ...
    'Use initial and coolant temperatures from 0 to 180 deg C.')

p.dt = 0.25;         % integration and command interval [s]
p.duration = 600;    % climb duration [s]
p.Cw = 6000;         % winding heat capacity [J/K]
p.Ch = 24000;        % housing heat capacity [J/K]
p.Gwh = 80;          % winding to housing [W/K]
p.Ghc = 100;         % housing to coolant [W/K]
p.k = 0.055;         % copper loss at 20 deg C [W/(N m)^2]
p.alpha = 0.00393;   % resistance slope relative to 20 deg C [1/K]
p.other = 400;       % constant-speed losses deposited in housing [W]
p.onset = 125;       % begin torque reduction [deg C]
p.cut = 160;         % zero torque at or above this temperature [deg C]

Climb = ["Standard"; "Standard"; "Stress"; "Stress"];
Policy = ["Fixed"; "Derated"; "Fixed"; "Derated"];
runs = cell(4,1);
values = zeros(4,4);
for i = 1:4
    q = simulate(climbs(ceil(i/2),:),mod(i,2)==0,p);
    % Each command covers the following interval. Exclude the last sample.
    gap = q.Request_Nm(1:end-1)-q.Delivered_Nm(1:end-1);
    values(i,:) = [max(q.Winding_C),mean(gap),max(gap),sum(gap)*p.dt];
    runs{i} = q;
end
metrics = [table(Climb,Policy),array2table(values,'VariableNames', ...
    {'PeakWinding_C','MeanUnmet_Nm','PeakUnmet_Nm','Unmet_Nms'})];
if showResults
    disp(metrics)
    writetable(metrics,'metrics.csv')
    plotClimbs(runs,p)
end
end

function q = simulate(inputRow,derate,p)
Time_s = (0:p.dt:p.duration).';
n = numel(Time_s);
Request_Nm = repmat(inputRow(1),n,1);
Coolant_C = repmat(inputRow(2),n,1);
Winding_C = zeros(n,1);
Housing_C = zeros(n,1);
Delivered_Nm = zeros(n,1);
Copper_W = zeros(n,1);
Winding_C(1) = inputRow(3);
Housing_C(1) = inputRow(3);
for k = 1:n
    w = Winding_C(k);
    h = Housing_C(k);
    factor = 1;
    if derate
        factor = min(1,max(0,(p.cut-w)/(p.cut-p.onset)));
    end
    Delivered_Nm(k) = Request_Nm(k)*factor;
    Copper_W(k) = p.k*Delivered_Nm(k)^2*(1+p.alpha*(w-20));
    if k < n
        % Explicit Euler. Both states use the same old heat flows [W].
        internal = p.Gwh*(w-h);
        rejected = p.Ghc*(h-Coolant_C(k));
        Winding_C(k+1) = w+p.dt*(Copper_W(k)-internal)/p.Cw;
        Housing_C(k+1) = h+p.dt*(internal+p.other-rejected)/p.Ch;
    end
end
q = table(Time_s,Request_Nm,Coolant_C,Delivered_Nm,Winding_C,Housing_C,Copper_W);
end

function plotClimbs(runs,p)
fig = figure('Color','w','Name','Motor thermal derating', ...
    'Position',[50 50 1080 680]);
names = {'Standard climb','Stress climb'};
for j = 1:2
    a = runs{2*j-1};
    b = runs{2*j};
    t = a.Time_s/60;
    x = 0.085+0.49*(j-1);
    ax = axes('Parent',fig,'Position',[x 0.59 0.38 0.32]);
    plot(ax,t,a.Winding_C,'-',t,b.Winding_C,'--','LineWidth',1.8)
    yline(ax,p.onset,':','125 C onset')
    title(ax,names{j})
    ylabel(ax,'Winding temperature (deg C)')
    grid(ax,'on')
    legend(ax,{'Fixed','Derated'},'Location','best')
    ax = axes('Parent',fig,'Position',[x 0.17 0.38 0.30]);
    plot(ax,t,a.Delivered_Nm,'-',t,b.Delivered_Nm,'--','LineWidth',1.8)
    ylabel(ax,'Delivered torque (N m)')
    xlabel(ax,'Time (min)')
    ylim(ax,[0 260])
    grid(ax,'on')
end
annotation(fig,'textbox',[0.01 0.01 0.98 0.075],'EdgeColor','none', ...
    'HorizontalAlignment','center','FontSize',10,'String', ...
    'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
end
