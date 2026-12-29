function r = batterySOC(stepS, showPlot)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%BATTERYSOC Compare four numerical methods against exact coulomb counting.
% Positive current discharges a 60 Ah pack. Negative current recovers charge.
if nargin < 1, stepS = 15; end
if nargin < 2, showPlot = nargout == 0; end
validateattributes(stepS,{'numeric'},{'real','scalar','finite','>=',0.1,'<=',300});
stepS = double(stepS);
durationS = 600;
t = (0:stepS:durationS)';
if t(end) < durationS, t(end+1) = durationS; end
initial = 80;
capacityAh = 60;
w = 2*pi/180;
current = @(s) 24 + 42*sin(w*s) + 10*cos(2*w*s);
scale = 100/(3600*capacityAh);
rate = @(s) -scale*current(s);
exact = initial - scale*(24*t + (42/w)*(1-cos(w*t)) + (5/w)*sin(2*w*t));
% With a time-only derivative, RK4 has two identical midpoint slopes.
h = diff(t);
a = rate(t(1:end-1));
b = rate(t(1:end-1)+h/2);
c = rate(t(2:end));
increments = [h.*a, h.*(a+c)/2, h.*(a+4*b+c)/6];
fixed = initial + [zeros(1,3);cumsum(increments,1)];
options = odeset('RelTol',1e-10,'AbsTol',1e-11,'MaxStep',2);
[~, adaptive] = ode45(@(s,unused) rate(s),t,initial,options);
r.timeS = t;
r.currentA = current(t);
r.capacityAh = capacityAh;
r.methods = {'Euler','Heun','RK4','ode45'};
r.socPct = [fixed adaptive];
r.exactPct = exact;
r.errorPP = r.socPct-exact;
r.maxErrorPP = max(abs(r.errorPP),[],1);
if showPlot
    f = figure('Name','EV state of charge','Color','white','Position',[80 70 960 680]);
    if isprop(f,'Theme'), theme(f,'light'); end
    a1 = axes('Parent',f,'Position',[.1 .63 .85 .3]);
    plot(a1,t,[exact r.socPct],'LineWidth',1.5);
    legend(a1,[{'Exact'} r.methods],'Location','southwest','NumColumns',3);
    grid(a1,'on'); ylabel(a1,'Charge (%)');
    title(a1,sprintf('60 Ah pack   |   %.3g s nominal output interval',stepS));
    a2 = axes('Parent',f,'Position',[.1 .17 .85 .32]);
    semilogy(a2,t,max(abs(r.errorPP),1e-12),'LineWidth',1.5);
    grid(a2,'on'); ylabel(a2,'Absolute error (percentage points)');
    xlabel(a2,'Time (s)'); legend(a2,r.methods,'Location','southeast');
    title(a2,'Errors below 10^{-12} are shown at the plot floor');
    annotation(f,'textbox',[.01 .01 .98 .06],'String', ...
        'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.', ...
        'EdgeColor','none','HorizontalAlignment','center','FontSize',9);
end
end
