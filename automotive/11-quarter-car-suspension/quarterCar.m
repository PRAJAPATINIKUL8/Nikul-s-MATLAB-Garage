function [metrics,runs] = quarterCar(showPlots,scale)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% QUARTERCAR Compare two dampers on identical synthetic roads.
% quarterCar() plots both cases and writes metrics.csv in the current folder.
% quarterCar(false) returns data without graphics or file writes.
% Optional road amplitude multiplier (0 gives the flat-road test).
if nargin < 1, showPlots = true; end
if nargin < 2, scale = 1; end
validateattributes(scale,{'double'},{'real','scalar','finite','nonnegative'});
p.ms = 300;      % sprung mass [kg]
p.mu = 40;       % unsprung mass [kg]
p.ks = 18000;    % suspension stiffness [N/m]
p.kt = 190000;   % tyre stiffness [N/m]
p.fixed = 1500;  % passive damping [N s/m]
p.low = 500;     % damper lower bound [N s/m]
p.high = 3500;   % damper upper bound [N s/m]
p.sky = 2600;    % target skyhook coefficient [N s/m]
p.epsV = 0.01;   % regularisation near zero relative speed [m/s]
t = (0:6000)'/1000;  % common output grid [s]
options = odeset('RelTol',1e-8,'AbsTol',1e-10,'MaxStep',0.002);
Road = ["Bump"; "Bump"; "Rough"; "Rough"];
Damper = repmat(["Fixed"; "Semi-active"],2,1);
BodyRMS_m_s2 = zeros(4,1);
PeakTravel_mm = zeros(4,1);
runs = cell(4,1);
for i = 1:4
    bump = (i <= 2);
    adaptive = (mod(i,2) == 0);
    road = @(s) scale*profile(s,bump);
    rhs = @(s,y) dynamics(y,road(s),adaptive,p);
    [~,x] = ode45(rhs,t,zeros(4,1),options);
    [dx,c] = dynamics(x.',road(t.'),adaptive,p);
    a = dx(3,:).';
    travel = 1000*(x(:,1)-x(:,2));
    BodyRMS_m_s2(i) = sqrt(mean(a.^2));
    PeakTravel_mm(i) = max(abs(travel));
    runs{i} = table(t,road(t),x(:,1),x(:,2),x(:,3),x(:,4),a,dx(4,:).', ...
        travel,c.','VariableNames',{'Time_s','Road_m','Body_m','Wheel_m', ...
        'Body_m_s','Wheel_m_s','Body_m_s2','Wheel_m_s2','Travel_mm','C_Ns_m'});
end
metrics = table(Road,Damper,BodyRMS_m_s2,PeakTravel_mm);
if showPlots
    disp(metrics)
    writetable(metrics,'metrics.csv')
    compareRuns(runs)
end
end

function r = profile(t,bump)
% Heights [m], time [s], frequencies [Hz]. Fade rough road at both ends.
if bump
    phase = min(1,max(0,(t-0.5)/0.24));
    r = 0.05*sin(pi*phase).^2;
else
    fade = sin((pi/2)*min(1,min(t,6-t)/0.4)).^2;
    r = fade.*(0.009*sin(2*pi*1.25*t) + 0.005*sin(2*pi*3.4*t) ...
        + 0.002*sin(2*pi*9*t));
end
end

function [dx,c] = dynamics(x,r,adaptive,p)
% Columns are [body height, wheel height, body speed, wheel speed]' in SI.
% Upward is positive. Heights are offsets from static equilibrium.
dv = x(3,:)-x(4,:);
if adaptive
    % Minimise (c*dv - sky*vBody)^2 + (epsV*c)^2 within the bounds.
    target = p.sky*x(3,:).*dv./(dv.^2+p.epsV^2);
    c = min(p.high,max(p.low,target));
else
    c = p.fixed*ones(size(dv));
end
force = p.ks*(x(1,:)-x(2,:)) + c.*dv;
dx = [x(3:4,:); -force/p.ms; (force+p.kt*(r-x(2,:)))/p.mu];
end

function compareRuns(runs)
fig = figure('Name','Quarter-car suspension','Color','w', ...
    'Position',[60 60 1080 650]);
labels = {'Bump','Rough track'};
fields = {'Body_m_s2','Travel_mm'};
units = {'Body acceleration (m/s^2)','Suspension travel (mm)'};
for col = 1:2
    fixed = runs{2*col-1};
    semi = runs{2*col};
    for row = 1:2
        ax = axes('Parent',fig,'Position',[0.08+0.49*(col-1) ...
            0.60-0.43*(row-1) 0.39 0.30]);
        plot(ax,fixed.Time_s,fixed.(fields{row}),'-', ...
            semi.Time_s,semi.(fields{row}),'--','LineWidth',1.25)
        grid(ax,'on')
        ylabel(ax,units{row})
        if col == 1, xlim(ax,[0.3 2.5]); end
        if row == 1
            title(ax,labels{col})
            legend(ax,{'Fixed','Semi-active'},'Location','best')
        else
            xlabel(ax,'Time (s)')
        end
    end
end
annotation(fig,'textbox',[0.01 0.01 0.98 0.08],'EdgeColor','none', ...
    'HorizontalAlignment','center','FontSize',10,'String', ...
    'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
end
