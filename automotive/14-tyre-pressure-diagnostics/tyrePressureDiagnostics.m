function [metrics,runs] = tyrePressureDiagnostics(showResults,rate,noiseScale)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
% TYREPRESSUREDIAGNOSTICS Compare leak alarms on the same pressure samples.
% tyrePressureDiagnostics() plots results and writes tyreMetrics.csv.
% tyrePressureDiagnostics(false) runs without graphics or file writes.
% Optional rate [kPa/h at 20 deg C] and sensor disturbance multiplier [-].
if nargin<1, showResults = true; end
if nargin<2, rate = 1; end
if nargin<3, noiseScale = 1; end
validateattributes(rate,{'double'},{'real','scalar','finite','>',0,'<=',3})
validateattributes(noiseScale,{'double'},{'real','scalar','finite','>=',0,'<=',1})

p.refK = 293.15;       % reference gas temperature [K]
p.refAbs = 331.325;    % known initial absolute pressure [kPa]
p.interval = 5;        % sample interval [min]
p.start = 48*60;       % simulated leak onset [min]
p.trip = 12;           % loss threshold [kPa]
p.clear = 8;           % reset threshold [kPa]
p.confirm = 3;         % consecutive samples required
Time_min = (0:p.interval:72*60).';
h = Time_min/60;
gasC = interp1([0 8 16 24 32 40 48 60 72], ...
    [20 -8 20 20 -14 20 20 34 20],h,'linear');
Temp_C = gasC + noiseScale*0.25*cos(2*pi*Time_min/235);
% Repeatable pressure ripple [kPa] and one isolated low reading at hour 22.
err = noiseScale*(0.4*sin(2*pi*Time_min/185)-16*(Time_min==1320));
Scenario = ["Sealed";"Sealed";"Leak";"Leak"];
Method = ["Raw";"Compensated";"Raw";"Compensated"];
runs = cell(2,1);
values = nan(4,3);
for j = 1:2
    TrueLoss_kPa = (j-1)*rate*max(0,(Time_min-p.start)/60);
    % Fixed volume. The reference-temperature pressure tracks gas amount.
    Abs_kPa = (p.refAbs-TrueLoss_kPa).*(gasC+273.15)/p.refK + err;
    RawLoss_kPa = p.refAbs-Abs_kPa;
    CompLoss_kPa = p.refAbs-Abs_kPa*p.refK./(Temp_C+273.15);
    RawAlarm = detectLoss(RawLoss_kPa,p);
    CompAlarm = detectLoss(CompLoss_kPa,p);
    runs{j} = table(Time_min,Temp_C,Abs_kPa,RawLoss_kPa,CompLoss_kPa, ...
        TrueLoss_kPa,RawAlarm,CompAlarm);
    % Ground truth enters scoring only. A persistent alarm counts once.
    healthy = (j==1) | (Time_min<p.start);
    flags = [RawAlarm CompAlarm];
    for k = 1:2
        on = flags(:,k);
        rise = on & ~[false;on(1:end-1)];
        wrong = healthy & on;
        delay = NaN;
        first = find(rise & ~healthy,1);
        if ~isempty(first), delay = Time_min(first)-p.start; end
        values(2*j-2+k,:) = [sum(rise & healthy), ...
            p.interval*sum(wrong(1:end-1)),delay];
    end
end
metrics = [table(Scenario,Method),array2table(values,'VariableNames', ...
    {'FalseEvents','FalseMinutes','Delay_min'})];
if showResults
    disp(metrics)
    writetable(metrics,'tyreMetrics.csv')
    plotComparison(runs,p)
end
end

function alarm = detectLoss(loss,p)
alarm = false(size(loss));
count = 0;
active = false;
for i = 1:numel(loss)
    if loss(i)>=p.trip
        count = count+1;
    else
        count = 0;
    end
    if count>=p.confirm
        active = true;
    elseif loss(i)<=p.clear
        active = false;
    end
    alarm(i) = active;
end
end

function plotComparison(runs,p)
fig = figure('Name','Tyre pressure diagnostics','Color','w', ...
    'Position',[50 50 1060 680]);
names = {'Sealed tyre','Slow leak from hour 48'};
for j = 1:2
    q = runs{j};
    ax = axes('Parent',fig,'Position',[0.09 0.60-0.43*(j-1) 0.86 0.31]);
    plot(ax,q.Time_min/60,q.RawLoss_kPa,'-',q.Time_min/60,q.CompLoss_kPa, ...
        '--',q.Time_min/60,q.TrueLoss_kPa,':','LineWidth',1.5)
    yline(ax,p.trip,'--','Trip')
    if j==2, xline(ax,p.start/60,':','Leak'); end
    ylabel(ax,'Pressure loss (kPa)')
    title(ax,names{j})
    grid(ax,'on')
    xlim(ax,[0 72])
    if j==1
        legend(ax,{'Raw','Compensated','True loss'},'Location','northeast')
    else
        xlabel(ax,'Elapsed time (h)')
    end
end
annotation(fig,'textbox',[0.01 0.01 0.98 0.075],'EdgeColor','none', ...
    'HorizontalAlignment','center','FontSize',10,'String', ...
    'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.');
end
