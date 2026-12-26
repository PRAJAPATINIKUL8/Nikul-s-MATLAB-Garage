function varargout = NikulCoolingDiagnostics(showUI,stress)
% Cooling fault detection | Nikul Prajapati
% NikulCoolingDiagnostics opens the dashboard. Use [D,S] = NikulCoolingDiagnostics(false) for data
% and summary, or [D,S] = NikulCoolingDiagnostics(false,true) for the stress case.
% Deterministic teaching model. All inputs are synthetic, in the units shown.
% No connection to hardware. MATLAB only. See simulateCase below for equations.
if nargin<1, showUI=true; end
if nargin<2, stress=false; end
[D,S] = simulateCase(stress);
if nargout>0, varargout{1}=D; end
if nargout>1, varargout{2}=S; end
if ~showUI, return; end
t=D{:,1}; n=height(D); k=1; duration=22;
bg=[.038 .074 .125]; panel=[.072 .129 .202]; well=[.04 .085 .14];
white=[.94 .97 1]; gray=[.65 .75 .85]; mint=[.24 .88 .73]; amber=[1 .68 .32];
red=[1 .38 .4]; blue=[.34 .72 1]; steel=[.22 .32 .43]; accent=mint;
scr=get(groot,'ScreenSize'); sc=min([.965 .93*scr(3)/1080 .86*scr(4)/680]);
fs=max(.58,sc);
fig=figure('Name','Nikul Prajapati | Cooling fault detection','NumberTitle','off', ...
    'WindowStyle','normal','MenuBar','none','ToolBar','none','Color',bg, ...
    'Units','pixels','Position',[44 14 1080*sc 680*sc]);
if nargout>2, varargout{3}=fig; end
ax=axes('Parent',fig,'Position',[0 0 1 1],'Visible','off','XLim',[0 1080], ...
    'YLim',[0 680],'NextPlot','add','SortMethod','childorder');
txt(29,654,'NIKUL PRAJAPATI     /     DATA CENTRE LAB      03  /  05',10,accent,'bold');
txt(28,614,'Cooling fault detection',20,white,'bold');
clockText=txt(1028,650,'',12,white,'bold'); set(clockText,'HorizontalAlignment','right');
state=txt(1028,615,'',12,accent,'bold'); set(state,'HorizontalAlignment','right');
rect(26,306,618,277,panel); rect(657,306,397,277,panel);
txt(44,562,'VIRTUAL SENSORS    /    FAULT ISOLATION',10,gray,'bold');
titles={'INJECTED CONDITION   /   TEST LABEL','DIAGNOSTIC OUTPUT','CORRECT CLASSIFICATIONS   /   FALSE ALARM STARTS','LONGEST DETECTION DELAY SO FAR'};
values=gobjects(1,4);
for row=1:4
    yy=562-65*(row-1);
    txt(680,yy,titles{row},9,gray,'bold');
    values(row)=txt(680,yy-28,'',15,white,'bold');
    if row<4, rect(679,yy-46,352,1,steel); end
end
types={'Normal','Blocked filter','Coolant leak','Fan degradation'};
disk(115,452,54,steel); disk(115,452,48,well);
rotor=wire([75 155],[452 452],mint,6);
wire([180 277],[452 452],steel,9);
filterBox=rect(222,397,55,111,blue);
for a0=1:7, rect(224,393+14*a0,50,5,well); end
rect(444,394,145,124,steel);
for a0=1:5
    rect(451,378+23*a0,131,18,bg); disk(569,387+23*a0,3,mint);
end
wind=line(ax,NaN,NaN,'LineStyle','none','Marker','>','Color',blue,'MarkerSize',7);
wire([104 104 516 516],[392 371 371 394],blue,5);
leakMark=disk(348,368,6,blue);
txt(74,534,'Fan drive',10,white,'bold'); txt(219,534,'Filter',10,white,'bold');
txt(453,534,'Rack bank',10,white,'bold');
fanLabel=txt(57,337,'',10,gray,'bold'); pipeLabel=txt(203,337,'',10,gray,'bold');
tempLabel=txt(461,337,'',10,gray,'bold');
% Traces use simulated time. Rendering skips frames on slow clients.
traces=gobjects(2,2); heads=gobjects(2,2);
A={[D.Air_pct D.Fan_pct],[D.Temp_C 28+0*t]}; cap={'Air path  /  % of nominal','Rack temperature  /  C'}; keys={'Airflow','Fan speed';'Rack inlet','Warning level'};
for col=1:2
    x0=26+520*(col-1);
    rect(x0,75,508,217,panel);
    txt(x0+18,270,cap{col},11,white,'bold');
    yy=A{col}; lo=min(yy(:)); hi=max(yy(:)); margin=max(.08*(hi-lo),.02);
    chart=axes('Parent',fig,'Units','normalized','Position',[(x0+56)/1080 110/680 429/1080 123/680], ...
        'XLim',[0 t(end)],'YLim',[lo-margin hi+margin],'Color',well,'FontSize',8.5*fs, ...
        'XColor',gray,'YColor',gray,'XGrid','on','YGrid','on','NextPlot','add','Box','off');
    colors=[accent;amber];
    for lineNo=1:2
        clr=colors(lineNo,:);
        traces(col,lineNo)=line(chart,NaN,NaN,'Color',clr,'LineWidth',1.8);
        if lineNo==2, set(traces(col,lineNo),'LineStyle','--'); end
        heads(col,lineNo)=line(chart,NaN,NaN,'Color',clr,'Marker','.','MarkerSize',14);
        txt(x0+18+(lineNo-1)*223,249,keys{col,lineNo},9,clr,'bold');
    end
    txt(x0+401,86,'Time (s)',8,gray,'normal');
end
btn=button(26,109,'Pause',@toggle);
button(145,102,'Replay',@replay);
button(257,121,'Save CSV',@saveData);
if stress, next='Run standard'; else, next='Run stress test'; end
button(388,174,next,@switchCase);
txt(594,38,'Time',10,gray,'bold');
slider=uicontrol(fig,'Style','slider','Units','normalized','Position',[650/1080 25/680 397/1080 24/680], ...
    'Min',1,'Max',n,'Value',1,'SliderStep',[1 max(1,round(n/10))]/(n-1),'Callback',@seek);
tm=timer('Name','NikulCoolingDiagnostics','ExecutionMode','fixedSpacing','Period',.05,'TimerFcn',@tick);
set(fig,'DeleteFcn',@finish);
startAt=1; origin=tic;
renderFrame(); drawnow;
if isgraphics(fig), play(); end
    function renderFrame()
        if stress, mode='STRESS'; else, mode='STANDARD'; end
        set(clockText,'String',sprintf('%s    /    %.2f s',mode,t(k)));
        set(slider,'Value',k);
        truth=D.Injected(k); code=D.Detected(k);
        statusColor=mint; msg='Monitoring';
        if code~=0, statusColor=red; msg=types{code+1}; end
        clrF=blue; if truth==1, clrF=amber; end
        set(filterBox,'FaceColor',clrF);
        angle0=D.Angle(k)+[0 pi/2 pi 3*pi/2];
        set(rotor,'XData',115+reshape([zeros(1,4);40*cos(angle0);nan(1,4)],1,[]), ...
            'YData',452+reshape([zeros(1,4);40*sin(angle0);nan(1,4)],1,[]));
        set(wind,'XData',286+145*mod((1:5)/5+D.AirTravel(k)/35,1),'YData',452*ones(1,5));
        if truth==2
            set(leakMark,'Visible','on','Position',[340 350-19*mod(t(k)/7,1) 11 14]);
        else
            set(leakMark,'Visible','off');
        end
        set(fanLabel,'String',sprintf('Fan %.0f %%',D.Fan_pct(k)));
        set(pipeLabel,'String',sprintf('Flow gap %.2f L/s',D.Gap_Lps(k)));
        set(tempLabel,'String',sprintf('%.1f C',D.Temp_C(k)));
        val={types{truth+1},types{code+1},sprintf('%.1f %%  /  %d',D.Accuracy_pct(k),D.FalseStarts(k)), ...
            sprintf('%.0f s',D.LongestDelay_s(k))};
        set(state,'String',msg,'Color',statusColor);
        for ii=1:4, set(values(ii),'String',val{ii}); end
        for cc=1:2
            for jj=1:2
                set(traces(cc,jj),'XData',t(1:k),'YData',A{cc}(1:k,jj));
                set(heads(cc,jj),'XData',t(k),'YData',A{cc}(k,jj));
            end
        end
        drawnow limitrate nocallbacks;
    end
    function tick(~,~)
        if ~isgraphics(fig), return; end
        k=min(n,startAt+round((n-1)*toc(origin)/duration));
        if k==n, stop(tm); set(btn,'String','Play'); end
        renderFrame();
    end
    function play()
        startAt=k; origin=tic; set(btn,'String','Pause'); start(tm);
    end
    function toggle(~,~)
        if strcmp(tm.Running,'on')
            stop(tm); set(btn,'String','Resume');
        else
            if k==n, k=1; end
            play();
        end
    end
    function replay(~,~)
        stop(tm); k=1; play();
    end
    function seek(src,~)
        stop(tm); k=round(src.Value); set(btn,'String','Play'); renderFrame();
    end
    function switchCase(~,~)
        stop(tm); NikulCoolingDiagnostics(true,~stress); delete(fig);
    end
    function saveData(~,~)
        stop(tm); set(btn,'String','Play');
        if stress, suffix='_Stress'; else, suffix='_Standard'; end
        [fn,folder]=uiputfile('*.csv','Save full time series',['NikulCoolingDiagnostics' suffix '.csv']);
        if ~isequal(fn,0), writetable(D,fullfile(folder,fn)); end
    end
    function finish(~,~)
        if isvalid(tm), stop(tm); delete(tm); end
    end
    function h=button(bx,bw,str,cb)
        h=uicontrol(fig,'Style','pushbutton','Units','normalized','Position',[bx/1080 17/680 bw/1080 39/680], ...
          'String',str,'Callback',cb,'FontWeight','bold','FontSize',10*fs);
    end
    function h=txt(tx,ty,str,sz,clr0,wt)
        h=text(ax,tx,ty,str,'Interpreter','none','FontSize',sz*fs,'Color',clr0,'FontWeight',wt);
    end
    function h=rect(rx,ry,rw,rh,fc)
        h=rectangle('Parent',ax,'Position',[rx ry rw rh],'FaceColor',fc,'EdgeColor','none');
    end
    function h=disk(cx,cy,rad,fc)
        h=rect(cx-rad,cy-rad,rad*2,rad*2,fc); set(h,'Curvature',[1 1]);
    end
    function h=wire(wx,wy,clr1,lw)
        h=line(ax,wx,wy,'LineWidth',lw,'Color',clr1);
    end
end

function [D,S]=simulateCase(stress)
% Synthetic fault injection, noisy readings and independent rule-based detector.
% Detector sees only flow imbalance, differential pressure and tachometer.
% Require three consecutive equal indications before changing alarm state.
t=(0:360)'; n=numel(t); noise=1+2*stress;
filter=t>=45 & t<110; leak=t>=141 & t<209; fan=t>=245 & t<319;
truth=filter+2*leak+3*fan;
ramp=@(start) min(1,max(0,(t-start+1)/(10+9*stress)));
z=filter.*ramp(45); w=leak.*ramp(141); v=fan.*ramp(245);
rpm=100-48*v+noise*2.7*sin(.37*t);
air=100-36*z-42*v+noise*1.6*cos(.58*t);
dp=60+85*z+noise*5*cos(t/4);
inlet=5+.03*sin(t/6); outlet=inlet-.85*w-.08*noise*sin(.41*t);
gap=inlet-outlet; temp=23*ones(n,1);
raw=zeros(n,1); raw(dp>102)=1; raw(gap>.41)=2; raw(rpm<76)=3;
det=zeros(n,1); delay=zeros(n,1);
for i=2:n
    temp(i)=temp(i-1)+(23+.15*(100-air(i))+9*gap(i)-temp(i-1))/13;
    det(i)=det(i-1);
    if i>=3 && all(raw(i-2:i)==raw(i)), det(i)=raw(i); end
end
for j=1:3
    a=find(truth==j,1); b=find(truth==j & det==j,1);
    assert(~isempty(b),'A fault was missed.'); delay(b)=t(b)-t(a);
end
longest=cummax(delay); correct=100*cumsum(det==truth)./(1:n)';
falseStarts=cumsum(truth==0 & det>0 & [true;diff(det)~=0]);
D=table(t,truth,det,rpm,air,dp,inlet,outlet,gap,temp,correct,falseStarts,longest,cumsum(rpm/400),cumsum(air/100), ...
 'VariableNames',{'Time_s','Injected','Detected','Fan_pct','Air_pct','Filter_Pa','In_Lps','Out_Lps','Gap_Lps', ...
 'Temp_C','Accuracy_pct','FalseStarts','LongestDelay_s','Angle','AirTravel'});
S=struct('accuracy_pct',correct(end),'falseStarts',falseStarts(end),'maxDelay_s',longest(end),'peak_C',max(temp));
end
