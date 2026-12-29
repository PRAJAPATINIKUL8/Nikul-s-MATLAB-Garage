function r = motor_energy_efficiency_nikul(t, powerKW, showPlot)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%MOTOR_ENERGY_EFFICIENCY_NIKUL Integrate signed electrical power over time.
% The historical filename is retained. Efficiency needs a second power trace.
if nargin == 0
    t = 0:10;
    powerKW = [0 5 9 15 20 18 16 12 8 4 0];
elseif nargin == 1
    error('Garage:MissingPower','Supply both time and power.');
end
if nargin < 3
    showPlot = nargout == 0;
end
validateattributes(t,{'numeric'},{'real','finite','vector','nonempty'});
validateattributes(powerKW,{'numeric'},{'real','finite','vector','nonempty'});
t = double(t(:));
powerKW = double(powerKW(:));
dt = diff(t);
if numel(t) < 2 || numel(t) ~= numel(powerKW) || any(dt <= 0)
    error('Garage:TimeGrid','Use equal lengths and increasing timestamps.');
end
r.timeS = t;
r.powerKW = powerKW;
r.leftKJ = sum(powerKW(1:end-1).*dt);
r.cumulativeKJ = [0; cumsum(0.5*(powerKW(1:end-1)+powerKW(2:end)).*dt)];
r.energyKJ = r.cumulativeKJ(end);
r.energyKWh = r.energyKJ/3600;
r.trapzKJ = trapz(t,powerKW);
if showPlot
    f = figure('Name','Motor energy','Color','white','Position',[80 80 920 610]);
    if isprop(f,'Theme'), theme(f,'light'); end
    a = axes('Parent',f,'Position',[.10 .62 .85 .31]);
    plot(a,t,powerKW,'-o','LineWidth',1.8);
    grid(a,'on'); ylabel(a,'Power (kW)');
    title(a,sprintf('Left hold %.3f kJ   |   Trapezoids %.3f kJ',r.leftKJ,r.energyKJ));
    b = axes('Parent',f,'Position',[.10 .18 .85 .31]);
    plot(b,t,r.cumulativeKJ,'LineWidth',2,'Color',[0.04 0.47 0.40]);
    grid(b,'on'); xlabel(b,'Time (s)'); ylabel(b,'Net energy (kJ)');
    annotation(f,'textbox',[.01 .01 .98 .06],'String', ...
        'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.', ...
        'EdgeColor','none','HorizontalAlignment','center','FontSize',9);
end
end
