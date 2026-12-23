%S09_FIGURES Draw every figure in docs/figures from the saved results.
root = setupPaths(); out = fullfile(root,'docs','figures'); data = fullfile(root,'data');
res = @(f) fullfile(root,'results',f);
blue = [0.11 0.36 0.62]; orange = [0.85 0.45 0.12]; grey = [0.62 0.64 0.67]; dark = [0.15 0.16 0.18];
set(groot, 'defaultAxesFontName','Helvetica','defaultAxesFontSize',10,'defaultTextFontName','Helvetica', ...
    'defaultAxesBox','off','defaultAxesTickDir','out','defaultFigureColor','w', ...
    'defaultAxesXColor',dark,'defaultAxesYColor',dark,'defaultLineLineWidth',1.6,'defaultFigureVisible','off');
B = load(res('benchmark.mat')); cal = load(res('calibration.mat')); cal = cal.cal;

%% 1 the problem, on one phantom
k = find(strcmp(B.names,'05b')); f = figure('Position',[0 0 1180 320]);
[full, G] = loadHTC(data,'05b','full'); lim = loadHTC(data,'05b','limited');
g = fanGeometry(limitArc(full,0,359.75));
im = {max(0,fbpFan(getfield(limitArc(full,0,359.75),'sinogram'),g)), max(0,fbpFan(lim.sinogram,fanGeometry(lim))), B.X{k}, G};
ti = {'FBP, all 360 deg','FBP, 50 deg arc',sprintf('Proposed, 50 deg arc (MCC %.3f)',B.T.proposed(k)),'Reference segmentation'};
tiledlayout(1,4,'TileSpacing','compact','Padding','compact');
for i = 1:4, nexttile; imagesc(im{i}); axis image off; colormap gray; title(ti{i},'FontWeight','normal'); end
save1(f,out,'01_problem');

%% 2 calibration
f = figure('Position',[0 0 1180 360]); tiledlayout(1,3,'TileSpacing','compact','Padding','compact');
nexttile; plot(cal.sample(:,1),cal.sample(:,2),'.','Color',[blue 0.3],'MarkerSize',3); hold on
plot([0 70],[0 70]*cal.muEff,'--','Color',orange); xlabel('Chord through disc (mm)'); ylabel('Log-attenuation');
legend({'measured','thin-object slope'},'Location','northwest','Box','off'); title('Beam hardening','FontWeight','normal');
nexttile; plot(cal.sample(:,1),cal.sample(:,3),'.','Color',blue,'MarkerSize',3); hold on
plot([0 70],[0 70],'-','Color',orange,'LineWidth',1); xlabel('Chord through disc (mm)'); ylabel('Corrected path length (mm)');
title(sprintf('After correction, RMS %.2f mm',cal.rmsCorrected),'FontWeight','normal');
nexttile; imagesc(cal.angles,1:560,cal.errorMap,[-2.5 2.5]); colormap(gca,div(256)); c = colorbar; c.Label.String = 'mm';
xlabel('View angle (deg)'); ylabel('Detector cell'); title('Remaining error drifts with angle','FontWeight','normal');
save1(f,out,'02_calibration');

%% 3 parameter selection
R = readtable(res('tuning.csv')); R = R(R.weight == B.cfg.weight,:); lam = unique(R.lambda); rat = unique(R.ratio); gm = unique(R.gammaMax);
f = figure('Position',[0 0 1180 330]); tiledlayout(1,numel(gm),'TileSpacing','compact','Padding','compact');
lims = [max(0.5,min(R.meanMCC)) max(R.meanMCC)];
for i = 1:numel(gm)
    nexttile; M = zeros(numel(rat),numel(lam));
    for a = 1:numel(rat), for b = 1:numel(lam)
        M(a,b) = R.meanMCC(R.lambda==lam(b) & abs(R.ratio-rat(a))<1e-6 & R.gammaMax==gm(i)); end, end
    imagesc(M,lims); colormap(gca,seqmap(256)); axis tight
    set(gca,'XTick',1:numel(lam),'XTickLabel',compose('%g',lam),'YTick',1:numel(rat),'YTickLabel',compose('%.2g',rat),'YDir','normal','TickLength',[0 0]);
    for a = 1:numel(rat), for b = 1:numel(lam)
        cc = dark; if M(a,b) > mean(lims), cc = [1 1 1]; end
        text(b,a,sprintf('%.3f',M(a,b)),'HorizontalAlignment','center','Color',cc); end, end
    xlabel('\lambda'); title(sprintf('\\gamma_{max} = %g',gm(i)),'FontWeight','normal'); if i==1, ylabel('along / across penalty ratio'); end
end
save1(f,out,'03_tuning');

%% 4 comparison with the published challenge scores
P = readtable(res('published_scores.csv'),'TextType','string','VariableNamingRule','preserve'); arcs = 90:-10:30;
Y = P{:,2:8}; ours = B.L.sum_proposed'; fb = B.L.sum_fbpOrganisers';
f = figure('Position',[0 0 900 470]); hold on
h1 = plot(arcs,Y','-','Color',[grey 0.7],'LineWidth',1);
iw = find(P.finalPosition==1); im3 = find(P.finalPosition==3);
h2 = plot(arcs,Y(iw,:),'-o','Color',dark,'MarkerFaceColor',dark,'MarkerSize',4);
h3 = plot(arcs,Y(im3,:),'-s','Color',orange,'MarkerFaceColor',orange,'MarkerSize',5);
h4 = plot(arcs,ours,'-o','Color',blue,'MarkerFaceColor',blue,'LineWidth',2.4,'MarkerSize',6);
h5 = plot(arcs,fb,':','Color',dark);
set(gca,'XDir','reverse','XTick',30:10:90); xlim([28 92]); ylim([0.5 3.05]); grid on; set(gca,'GridAlpha',0.1);
xlabel('Angular range (deg)'); ylabel('Level score (sum of three MCC values, maximum 3)');
legend([h4 h2 h3 h1(1) h5],{'Proposed (no training data)','1st place, trained network','3rd place, directional TV','other entries','FBP and Otsu'},'Location','southwest','Box','off');
save1(f,out,'04_benchmark');

%% 5 gallery with error maps
f = figure('Position',[0 0 1300 620]); tl = tiledlayout(3,7,'TileSpacing','tight','Padding','compact');
for s = 1:3, for l = 1:7
    q = (l-1)*3+s; nexttile((s-1)*7+l); T = B.Gt{q}; I = B.B{q}; rgb = repmat(0.10*ones(512),1,1,3);
    rgb = paint(rgb,T&I,[0.93 0.93 0.93]); rgb = paint(rgb,I&~T,[0.85 0.45 0.12]); rgb = paint(rgb,T&~I,[0.25 0.55 0.85]);
    image(rgb(20:492,20:492,:)); axis image off; t = sprintf('%.3f',B.T.proposed(q));
    if s==1, t = {sprintf('%d deg',100-10*l), t}; end, title(t,'FontWeight','normal','FontSize',10);
end, end
xlabel(tl,'White: correct material.  Orange: material added.  Blue: material missed.  Numbers: MCC.','FontSize',11);
save1(f,out,'05_gallery');

%% 6 ablation
A = readtable(res('ablation.csv'),'TextType','string'); f = figure('Position',[0 0 900 330]);
d = A.total(2:end) - A.total(1); [d,o] = sort(d,'descend'); nm = A.variant(2:end); nm = nm(o);
barh(d,0.6,'FaceColor',blue,'EdgeColor','none'); set(gca,'YTick',1:numel(d),'YTickLabel',nm); xline(0,'Color',dark);
for i = 1:numel(d), text(min(d(i),0)-0.02,i,sprintf('%+.2f',d(i)),'HorizontalAlignment','right'); end
xlim([min(d)*1.15-0.1, max(0.1,max(d)*1.2)]); xlabel(sprintf('Change in total score when removed (full method %.2f of 21)',A.total(1)));
save1(f,out,'06_ablation');

%% 7 ill-posedness
I = load(res('illposedness.mat')); f = figure('Position',[0 0 1180 400]); tiledlayout(1,5,'TileSpacing','compact','Padding','compact');
nexttile([1 3]); x = (1:I.n)/I.n; co = interp1([0 1],[orange;blue],linspace(0,1,numel(I.arcs)));
for i = 1:numel(I.arcs), semilogy(x,I.S(:,i),'Color',co(i,:)); hold on; end
yline(1e-2,':','Color',dark); ylim([1e-6 1.2]); grid on; set(gca,'GridAlpha',0.1); xlabel('Singular value index / unknowns'); ylabel('Singular value / largest');
legend(compose('%d deg',I.arcs),'Location','southwest','Box','off');
for j = [2 I.n-3]
    nexttile; v = zeros(64); v(I.m30) = I.V30(:,j); imagesc(v,[-1 1]*max(abs(v(:)))); axis image off; colormap(gca,div(256));
    if j == 2, title('well determined mode, 30 deg','FontWeight','normal'); else, title('invisible mode, 30 deg','FontWeight','normal'); end
end
save1(f,out,'07_illposedness');

%% 8 edge visibility
V = readtable(res('visibility.csv')); f = figure('Position',[0 0 900 380]); n = height(V); yyaxis left
bar(1:n,V.medianErrorMm,0.6,'FaceColor',blue,'EdgeColor','none'); ylabel('Median boundary error (mm)'); set(gca,'YColor',blue);
yyaxis right; plot(1:n,100*V.fractionWithinHalfMm,'-o','Color',orange,'MarkerFaceColor',orange); ylim([0 100]); ylabel('Boundary within 0.5 mm (%)'); set(gca,'YColor',orange);
lab = compose('%d to %d',round(V.fromDeg),V.toDeg); lab{1} = 'visible'; set(gca,'XTick',1:n,'XTickLabel',lab); xlabel('Angle between edge normal and the measured range (deg)');
save1(f,out,'08_visibility');

%% 9 robustness
Q = load(res('robustness.mat')); f = figure('Position',[0 0 1180 380]); tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
nexttile; M = Q.N{:,2:end}; plot(1:size(M,1),M,'-o','Color',[grey 1],'MarkerFaceColor',grey,'MarkerSize',4,'LineWidth',1); hold on
plot(1:size(M,1),mean(M,2),'-o','Color',blue,'MarkerFaceColor',blue); lab = compose('%g',Q.N.I0); lab{1} = 'none'; set(gca,'XTick',1:size(M,1),'XTickLabel',lab);
ylim([0.5 1]); grid on; set(gca,'GridAlpha',0.1); xlabel('Added noise: photons per cell in air'); ylabel('MCC, 50 deg arc'); title('Grey: single phantoms. Blue: mean.','FontWeight','normal');
nexttile; hold on; cl = {orange, blue};
for i = 1:2, for j = 1:4, y = squeeze(Q.a(j,i,:)); scatter(j+(i-1.5)*0.3+0.05*linspace(-1,1,numel(y)),y,22,cl{i},'filled','MarkerFaceAlpha',0.6);
    plot(j+(i-1.5)*0.3+[-0.12 0.12],mean(y)*[1 1],'Color',dark); end, end
set(gca,'XTick',1:4,'XTickLabel',Q.P); ylim([0.3 1]); grid on; set(gca,'GridAlpha',0.1); ylabel('MCC'); title('Eleven arc positions. Orange: 30 deg. Blue: 50 deg.','FontWeight','normal');
save1(f,out,'09_robustness');
close all; set(groot,'defaultFigureVisible','on'); disp('figures written');

function save1(f,out,n), exportgraphics(f,fullfile(out,[n '.png']),'Resolution',150); close(f); end
function r = paint(r,m,c), for i = 1:3, t = r(:,:,i); t(m) = c(i); r(:,:,i) = t; end, end
function m = div(n), a = [0.11 0.36 0.62; 1 1 1; 0.85 0.45 0.12]; m = interp1([0 .5 1],a,linspace(0,1,n)); end
function m = seqmap(n), a = [0.94 0.96 0.98; 0.11 0.36 0.62]; m = interp1([0 1],a,linspace(0,1,n)); end
