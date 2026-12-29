function fig = Lateralmoviefcn(data, errors, wheelbase)
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
%LATERALMOVIEFCN Animate [x y headingRad xRef yRef timeS] and signed error.
if nargin < 3, wheelbase = 2.33; end
validateattributes(data,{'numeric'},{'real','finite','2d','ncols',6});
validateattributes(errors,{'numeric'},{'real','finite','vector','numel',size(data,1)});
validateattributes(wheelbase,{'numeric'},{'real','scalar','positive','finite'});
t = data(:,6);
if numel(t)<2 || any(diff(t)<=0)
    error('Garage:MovieTime','Provide at least two strictly increasing times.');
end
fig = figure('Name','Path replay','Color','white','Position',[60 60 940 640]);
if isprop(fig,'Theme'), theme(fig,'light'); end
a = axes('Parent',fig,'Position',[.09 .52 .86 .39]);
plot(a,data(:,4),data(:,5),'--','Color',[.27 .32 .39],'LineWidth',1.6);
hold(a,'on'); grid(a,'on');
trail = plot(a,nan,nan,'Color',[0.00 0.45 0.52],'LineWidth',2);
car = patch(a,nan(1,5),nan(1,5),[.97 .58 .25], ...
    'EdgeColor',[.62 .22 .06],'LineWidth',1.3,'FaceAlpha',.85);
front = plot(a,nan,nan,'Color',[.12 .20 .30],'LineWidth',3);
xlabel(a,'x (m)'); ylabel(a,'y (m)');
daspect(a,[1 1 1]);
legend(a,{'Reference','Vehicle path'},'Location','northwest','Orientation','horizontal');
b = axes('Parent',fig,'Position',[.09 .17 .86 .20]);
plot(b,t,errors,'LineWidth',1.5,'Color',[0 .38 .54]); hold(b,'on'); grid(b,'on');
pad = max(0.001,0.12*max(abs(errors)));
ylim(b,[min(errors)-pad max(errors)+pad]);
marker = plot(b,t(1),errors(1),'ko','MarkerFaceColor','k');
xlabel(b,'Time (s)'); ylabel(b,'Offset (m)');
annotation(fig,'textbox',[.01 .01 .98 .06],'String', ...
    'Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.', ...
    'EdgeColor','none','HorizontalAlignment','center','FontSize',9);
shape = [-0.8 wheelbase+0.8 wheelbase+0.8 -0.8 -0.8; -0.9 -0.9 0.9 0.9 -0.9];
stride = max(1,round(0.05/median(diff(t))));
for k = unique([1:stride:numel(t) numel(t)])
    if ~isgraphics(fig), break; end
    h = data(k,3);
    rotation = [cos(h) -sin(h);sin(h) cos(h)];
    corners = rotation*shape + data(k,1:2)';
    glass = rotation*[wheelbase wheelbase; -.77 .77] + data(k,1:2)';
    % A moving viewport retains the vehicle's proportions throughout the turn.
    xlim(a,data(k,1)+[-15 24]);
    ylim(a,data(k,2)+[-6 6]);
    set(car,'XData',corners(1,:),'YData',corners(2,:));
    set(front,'XData',glass(1,:),'YData',glass(2,:));
    set(trail,'XData',data(1:k,1),'YData',data(1:k,2));
    set(marker,'XData',t(k),'YData',errors(k));
    title(a,sprintf('Path replay at %.2f s   |   offset %+.3f m',t(k),errors(k)));
    drawnow;
end
end
