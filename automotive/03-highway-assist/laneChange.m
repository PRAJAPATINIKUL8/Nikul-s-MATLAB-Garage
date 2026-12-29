function r = laneChange(showPlot)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%LANECHANGE Follow a smooth 3.6 m lateral shift at constant forward speed.
% The path is sampled at the current vehicle x, not the nearest path point.
if nargin < 1, showPlot = nargout == 0; end
dt = 0.05;
v = 20;
t = (0:dt:10)';
x = zeros(size(t));
y = -1.8*ones(size(t));
heading = zeros(size(t));
delta = zeros(size(t));
for k = 1:numel(t)
    [ref, slope, curvature] = road(x(k));
    delta(k) = laneSteering(y(k)-ref, heading(k)-atan(slope), curvature);
    if k < numel(t)
        x(k+1) = x(k) + dt*v*cos(heading(k));
        y(k+1) = y(k) + dt*v*sin(heading(k));
        heading(k+1) = heading(k) + dt*v*tan(delta(k))/2.33;
    end
end
[reference,~,~] = road(x);
r.timeS = t;
r.xM = x;
r.yM = y;
r.headingRad = heading;
r.referenceM = reference;
r.steerRad = delta;
r.offsetM = y-reference;
r.baselineM = -1.8-road(v*t);
r.rmseM = sqrt(mean(r.offsetM.^2));
r.baselineRmseM = sqrt(mean(r.baselineM.^2));
if showPlot
    f = figure('Name','Lane change','Color','white','Position',[60 60 960 630]);
    if isprop(f,'Theme'), theme(f,'light'); end
    a = axes('Parent',f,'Position',[.10 .63 .85 .29]);
    plot(a,x,reference,'--',x,y,'-','LineWidth',1.8);
    grid(a,'on'); ylabel(a,'Lateral position (m)'); xlabel(a,'Distance x (m)');
    title(a,'Lane change at 20 m/s'); legend(a,'Reference','Vehicle','Location','southeast');
    b = axes('Parent',f,'Position',[.10 .18 .85 .29]);
    plot(b,t,100*r.offsetM,'LineWidth',1.6); grid(b,'on');
    ylabel(b,'Lateral offset (cm)'); xlabel(b,'Time (s)');
    title(b,sprintf('RMS offset %.2f cm',100*r.rmseM));
    annotation(f,'textbox',[.01 .01 .98 .06],'String', ...
        'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.', ...
        'EdgeColor','none','HorizontalAlignment','center','FontSize',9);
end
end

function [ref, slope, curvature] = road(x)
% Quintic smoothstep with zero slope and curvature at both ends.
u = min(1,max(0,(x-25)/100));
ref = -1.8 + 3.6*u.^3.*(10 - 15*u + 6*u.^2);
slope = (3.6/100)*30*u.^2.*(1-u).^2;
second = (3.6/100^2)*60*u.*(1-u).*(1-2*u);
curvature = second./(1+slope.^2).^(3/2);
end
