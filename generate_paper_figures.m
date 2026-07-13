function generate_paper_figures()
% GENERATE_PAPER_FIGURES
%   生成论文全部配图 Fig.7–Fig.18
%   运行前确保：
%     1. 当前目录含 @Mesh, @Physics, Models, Shapes
%     2. ./Results_Sweep/ 目录中有完整的仿真结果
%     3. summary.mat 已由 run_competition_sweep 生成
%
%   用法：generate_paper_figures()

% =========================================================================
%  ① 全局参数（与 run_competition_sweep.m 保持一致）
% =========================================================================
addpath(genpath('./Models'))
addpath(genpath('./Shapes'))

base.Lx       = 5e-3;
base.Ly       = 50e-3;
base.Nx       = 25;
base.Ny       = 250;
base.l        = 0.25e-3;
base.young    = 200e9;
base.Gc       = 50;
base.GDegrade = 0.9;
base.NL       = 1e6;
base.gb       = 30e3;
base.NT       = 1e2;
base.CL0      = 50;
base.tmax     = 10*3600;
base.sigma_c  = sqrt(base.young * base.Gc * 3 / (8 * base.l));
base.L_diff   = base.Lx * (1 - 0.4);   % = 3 mm
base.DL_ref   = 1e-9;
base.tau_D_ref = base.L_diff^2 / base.DL_ref;

sweepA.DL_vec  = logspace(-11, -8, 9);
sweepA.u_total = 0.022e-3;

sweepB.u_vec = [0.015e-3, 0.022e-3, 0.040e-3, 0.080e-3, 0.150e-3, 0.300e-3];
sweepB.DL    = 1e-9;

outroot = './Results_Sweep';
figdir  = './Figures_Paper';
mkdir(figdir);

% =========================================================================
%  ② 读取汇总数据
% =========================================================================
fn_summary = char(fullfile(outroot,'summary.mat'));
if exist(fn_summary,'file')
    d = load(fn_summary,'summary');
    A   = d.summary.A;
    B   = d.summary.B;
    ref = d.summary.ref;
else
    error('未找到 summary.mat，请先运行 run_competition_sweep()');
end

% tau_sigma（组A固定）
sigma_dot_A = base.young * (sweepA.u_total/base.Ly) / base.tmax;
tau_sigma_A = base.sigma_c / sigma_dot_A;

% =========================================================================
%  ③ 色彩方案（全文统一）
% =========================================================================
% 组A：蓝→绿→红 9色渐变（parula子集）
nA = length(sweepA.DL_vec);
nB = length(sweepB.u_vec);
cmA = parula(nA+2);  cmA = cmA(2:end-1,:);
% 组B：浅蓝→紫红 6色
cmB = cool(nB+2);   cmB = cmB(2:end-1,:);

blueA   = [0.18 0.49 0.87];
orangeB = [0.93 0.42 0.14];
gray0   = [0.45 0.45 0.45];
red_ref = [0.80 0.10 0.10];

lw = 1.8;   % linewidth
ms = 7;     % marker size
fs_ax = 11; % axis font size
fs_leg = 9; % legend font size

% =========================================================================
%  FIG 7 — Group A: C̄_L vs t
% =========================================================================
fig7 = figure('Name','Fig7_GroupA_CL','Position',[50 50 680 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

for i = 1:nA
    if ~isempty(A.tvec{i})
        plot(A.tvec{i}/3600, A.CLv{i}, '-', 'Color',cmA(i,:), ...
            'LineWidth',lw, 'DisplayName', ...
            sprintf('$D_L$=%.0e ($\\Lambda$=%.2f)', A.DL(i), A.Lam(i)));
    end
end
yline(base.CL0,'r--','LineWidth',1.6,'Alpha',0.7,...
    'Label','$C_{L0}=50$ mol m$^{-3}$','Interpreter','latex',...
    'LabelVerticalAlignment','bottom','FontSize',9);
xlabel('Time $t$ [h]','Interpreter','latex','FontSize',fs_ax);
ylabel('$\bar{C}_L$ [mol m$^{-3}$]','Interpreter','latex','FontSize',fs_ax);
title('Group A: Volume-averaged hydrogen concentration','FontSize',fs_ax,'FontWeight','normal');
leg = legend('Location','northwest','FontSize',fs_leg,...
    'Interpreter','latex','NumColumns',2);
leg.Title.String = '$D_L$ [m$^2$ s$^{-1}$]';
colormap(cmA); cb = colorbar('eastoutside');
cb.Label.String = 'D_L [m^2 s^{-1}] (log scale)';
set(cb,'Ticks',linspace(0,1,nA),'TickLabels',arrayfun(@(x)sprintf('%.0e',x),sweepA.DL_vec,'UniformOutput',false));
set(gca,'FontSize',fs_ax-1);
xlim([0, base.tmax/3600]); ylim([0, 55]);
pub_fmt(fig7, figdir, 'Fig7_GroupA_CL');

% =========================================================================
%  FIG 8 — Group A: L_frac vs t
% =========================================================================
fig8 = figure('Name','Fig8_GroupA_LFrac','Position',[50 50 680 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

Lfrac_init = 0.4 * base.Lx;   % 预置裂缝 = 0.4Lx = 2mm (m)
crack_thresh = (Lfrac_init + base.l)*1e3; % mm, t_crack 定义线

for i = 1:nA
    if ~isempty(A.LFv{i})
        h_c = plot(A.tvec{i}/3600, A.LFv{i}*1e3, '-', 'Color',cmA(i,:),'LineWidth',lw,...
            'DisplayName',sprintf('$D_L$=%.0e ($\\Lambda$=%.2f)',A.DL(i),A.Lam(i)));
        % 起裂时刻圆点
        if ~isnan(A.t_crack(i))
            [~,idx] = min(abs(A.tvec{i}-A.t_crack(i)));
            plot(A.t_crack(i)/3600, A.LFv{i}(idx)*1e3, 'o','Color',cmA(i,:),...
                'MarkerSize',ms,'MarkerFaceColor',cmA(i,:),'HandleVisibility','off');
        end
    end
end
% 无氢基准
if ~isempty(ref.tvec)
    plot(ref.tvec/3600, ref.LFv*1e3, 'k--','LineWidth',1.8,...
        'DisplayName','No-H baseline (GDegrade=0)');
end
% t_crack 定义线
yline(crack_thresh,'--','Color',[0.5 0.5 0.5],'LineWidth',1.2,...
    'Label','$a_0 + \ell$ (initiation threshold)','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',8);
yline(Lfrac_init*1e3,':','Color',[0.7 0.7 0.7],'LineWidth',1,...
    'Label','$a_0$ (initial crack)','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',8);

xlabel('Time $t$ [h]','Interpreter','latex','FontSize',fs_ax);
ylabel('$L_\mathrm{frac}$ [mm]','Interpreter','latex','FontSize',fs_ax);
title('Group A: Crack length evolution — $D_L$ sweep','FontSize',fs_ax,...
    'FontWeight','normal','Interpreter','latex');
legend('Location','southeast','FontSize',fs_leg,'Interpreter','latex','NumColumns',2);
set(gca,'FontSize',fs_ax-1);
xlim([0, base.tmax/3600]); ylim([0, 11]);
pub_fmt(fig8, figdir, 'Fig8_GroupA_LFrac');

% =========================================================================
%  FIG 9 — Group A: φ + C_L 场云图（3 DL × 2 时刻）
% =========================================================================
% 选 DL 快/中/慢，时刻：起裂前 / 起裂时
idx_DL = [nA, round(nA/2), 1];   % 快/中/慢
DL_labels = {'Fast ($D_L=10^{-8}$ m$^2$s$^{-1}$, $\Lambda=0.02$)',...
             'Mid ($D_L=3\times10^{-10}$, $\Lambda=0.57$)',...
             'Slow ($D_L=10^{-11}$, $\Lambda=17.96$)'};

fig9 = figure('Name','Fig9_GroupA_Contour','Position',[50 50 1200 620],...
    'Color','w','PaperPositionMode','auto');

plot_row = 0;
for k = 1:3
    i  = idx_DL(k);
    DL = sweepA.DL_vec(i);
    folder = char(fullfile(outroot,sprintf('GroupA_DL/DL_%s',sci2str(DL))));
    fn_phys = char(fullfile(folder,'end_physics.mat'));
    fn_end  = char(fullfile(folder,'end.mat'));

    if ~exist(fn_phys,'file'), continue; end
    d_phys = load(fn_phys,'mesh','physics');
    d_end  = load(fn_end,'t_crack','tvec');
    mesh    = d_phys.mesh;
    physics = d_phys.physics;

    % 时刻：t_crack 对应的最近断点
    if ~isnan(d_end.t_crack)
        [~, snap_idx] = min(abs(d_end.tvec - d_end.t_crack));
        snap_label = sprintf('$t = t_\\mathrm{crack} = %.1f$ h', d_end.t_crack/3600);
    else
        snap_idx = length(d_end.tvec);
        snap_label = sprintf('$t = t_\\mathrm{max}$');
    end

    % φ 场（行1）
    ax_phi = subplot(3,2,(k-1)*2+1);
    draw_nodal_field_ax(physics, mesh, 'phi', ax_phi);
    colormap(ax_phi, flipud(gray(256)));
    clim([0 1]); axis equal tight off;
    cb = colorbar('southoutside'); cb.Label.String = '\phi';
    title(ax_phi, [DL_labels{k} newline snap_label],...
        'Interpreter','latex','FontSize',8.5,'FontWeight','normal');
    if k==1, ylabel(ax_phi,'Damage $\phi$','Interpreter','latex','FontSize',9); end

    % C_L 场（行2）
    ax_CL = subplot(3,2,(k-1)*2+2);
    draw_nodal_field_ax(physics, mesh, 'CL', ax_CL);
    colormap(ax_CL, parula(256));
    clim([0 base.CL0]); axis equal tight off;
    cb = colorbar('southoutside'); cb.Label.String = 'C_L [mol m^{-3}]';
    if k==1, ylabel(ax_CL,'Hydrogen $C_L$','Interpreter','latex','FontSize',9); end
end

sgtitle('Group A: Phase-field and hydrogen concentration at crack initiation',...
    'FontSize',11,'Interpreter','latex');
pub_fmt(fig9, figdir, 'Fig9_GroupA_Contour');

% =========================================================================
%  FIG 10 — Group A: C_L 一维剖面（沿 x，裂缝平面）
% =========================================================================
fig10 = figure('Name','Fig10_GroupA_LineProfile','Position',[50 50 680 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

% 选中等速扩散 DL = 3e-10 (Λ≈0.57) 展示时间演化
i_mid = find(abs(sweepA.DL_vec - 3e-10) < 1e-12);
if ~isempty(i_mid)
    DL_plot = sweepA.DL_vec(i_mid);
    folder = char(fullfile(outroot,sprintf('GroupA_DL/DL_%s',sci2str(DL_plot))));
    fn_end = char(fullfile(folder,'end.mat'));
    fn_phys = char(fullfile(folder,'end_physics.mat'));

    if exist(fn_phys,'file')
        d_phys = load(fn_phys,'mesh','physics');
        d_end  = load(fn_end,'tvec','t_crack');
        mesh   = d_phys.mesh;
        physics= d_phys.physics;

        % 在 y = Ly/2 平面（裂缝平面）提取 C_L(x)
        % 节点坐标
        all_nodes = mesh.Nodes;
        y_target  = base.Ly/2;
        tol_y     = base.Ly/base.Ny/2;
        on_plane  = abs(all_nodes(:,2) - y_target) < tol_y;
        x_prof    = all_nodes(on_plane,1)*1e3;  % mm

        % 获取 CL DOF
        [dofT, dofStep] = physics.dofSpace.getDofType({'dx','dy','CL'});
        node_ids = find(on_plane);
        CL_dofs  = physics.dofSpace.getDofIndices(dofT(3), node_ids);
        CL_prof  = physics.StateVec{dofStep(3)}(CL_dofs);
        [x_sorted, ix] = sort(x_prof);
        CL_sorted = CL_prof(ix);

        plot(x_sorted, CL_sorted, 'b-','LineWidth',2,...
            'DisplayName',sprintf('$t = %.1f$ h (final)', d_end.tvec(end)/3600));

        % δ_diff 和 l/2 标注
        t_fin = d_end.tvec(end);
        delta_diff = sqrt(DL_plot * t_fin)*1e3;
        xline(delta_diff,'r--','LineWidth',1.4,...
            'Label',sprintf('$\\delta_{\\rm diff}=%.2f$ mm',delta_diff),...
            'Interpreter','latex','LabelVerticalAlignment','top','FontSize',8);
        xline(base.l/2*1e3,'k:','LineWidth',1.4,...
            'Label','$\ell/2$','Interpreter','latex',...
            'LabelVerticalAlignment','bottom','FontSize',8);
        xline(0.4*base.Lx*1e3,'g--','LineWidth',1,...
            'Label','Crack tip $a_0$','Interpreter','latex',...
            'LabelVerticalAlignment','bottom','FontSize',8);
    end
end

xlabel('$x$ [mm]','Interpreter','latex','FontSize',fs_ax);
ylabel('$C_L$ [mol m$^{-3}$]','Interpreter','latex','FontSize',fs_ax);
title(['Group A: $C_L$ profile along crack plane ($y=L_y/2$),' newline ...
    ' $D_L=3\times10^{-10}$ m$^2$s$^{-1}$ ($\Lambda=0.57$)'],...
    'Interpreter','latex','FontSize',fs_ax,'FontWeight','normal');
legend('Location','northeast','FontSize',fs_leg,'Interpreter','latex');
xlim([0 base.Lx*1e3]); ylim([0 base.CL0*1.15]);
set(gca,'FontSize',fs_ax-1);
pub_fmt(fig10, figdir, 'Fig10_GroupA_LineProfile');

% =========================================================================
%  FIG 11 — Group B: C̄_L vs t（曲线重合证明解耦）
% =========================================================================
fig11 = figure('Name','Fig11_GroupB_CL','Position',[50 50 680 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

% 所有组B用不同线型，颜色相近，视觉上叠合
lstyles = {'-','--',':','-.','--','-'};
markers = {'o','s','d','^','v','p'};
for i = 1:nB
    if ~isempty(B.tvec{i})
        plot(B.tvec{i}/3600, B.CLv{i}, lstyles{mod(i-1,6)+1},...
            'Color',cmB(i,:),'LineWidth',lw,'Marker',markers{mod(i-1,6)+1},...
            'MarkerSize',4,'MarkerIndices',1:15:length(B.tvec{i}),...
            'DisplayName',sprintf('$u_{\\rm total}$=%.0e m ($\\Lambda$=%.3f)',...
            B.u(i), B.Lam(i)));
    end
end
yline(base.CL0,'r--','LineWidth',1.5,...
    'Label','$C_{L0}=50$ mol m$^{-3}$','Interpreter','latex',...
    'LabelVerticalAlignment','bottom','FontSize',9);

% 注释
text(0.45,0.45,'All curves \textbf{coincide}:\newline$\bar{C}_L(t)$ is independent of $\dot{\varepsilon}$',...
    'Units','normalized','Interpreter','latex','FontSize',10,...
    'BackgroundColor',[1 1 0.85],'EdgeColor',[0.6 0.6 0],'LineWidth',0.8);

xlabel('Time $t$ [h]','Interpreter','latex','FontSize',fs_ax);
ylabel('$\bar{C}_L$ [mol m$^{-3}$]','Interpreter','latex','FontSize',fs_ax);
title('Group B: Volume-averaged hydrogen concentration','FontSize',fs_ax,'FontWeight','normal');
legend('Location','northwest','FontSize',fs_leg,'Interpreter','latex');
xlim([0 base.tmax/3600]); ylim([0 55]);
set(gca,'FontSize',fs_ax-1);
pub_fmt(fig11, figdir, 'Fig11_GroupB_CL');

% =========================================================================
%  FIG 12 — Group B: L_frac vs t（标注三子区间）
% =========================================================================
fig12 = figure('Name','Fig12_GroupB_LFrac','Position',[50 50 720 460],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

% 三区间背景色
eps_cH = sqrt(base.young * base.Gc*(1-base.GDegrade*0.917) * 3/(8*base.l)) / base.young;
eps_c  = base.sigma_c / base.young;
u_cH = eps_cH * base.Ly;
u_c  = eps_c  * base.Ly;

for i = 1:nB
    if ~isempty(B.LFv{i})
        plot(B.tvec{i}/3600, B.LFv{i}*1e3,'-','Color',cmB(i,:),'LineWidth',lw,...
            'DisplayName',sprintf('$u$=%.0e m ($\\Lambda$=%.3f)',B.u(i),B.Lam(i)));
        if ~isnan(B.t_crack(i))
            [~,idx] = min(abs(B.tvec{i}-B.t_crack(i)));
            plot(B.t_crack(i)/3600, B.LFv{i}(idx)*1e3,'o','Color',cmB(i,:),...
                'MarkerSize',ms,'MarkerFaceColor',cmB(i,:),'HandleVisibility','off');
        end
    end
end
if ~isempty(ref.tvec)
    plot(ref.tvec/3600, ref.LFv*1e3,'k--','LineWidth',1.8,...
        'DisplayName','No-H baseline');
end
yline((Lfrac_init+base.l)*1e3,'--','Color',gray0,'LineWidth',1.2,...
    'Label','Initiation threshold $a_0+\ell$','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',8);
yline(Lfrac_init*1e3,':','Color',[0.7 0.7 0.7],'LineWidth',1,...
    'Label','$a_0$','Interpreter','latex','FontSize',8);

% 区间标注
yl = ylim;
text(0.05, 0.15, {'H-saturation','required'},'Units','normalized',...
    'FontSize',8,'Color',cmB(1,:),'FontWeight','bold','Interpreter','none');
text(0.35, 0.15, {'H accelerates','mechanical'},'Units','normalized',...
    'FontSize',8,'Color',cmB(4,:),'FontWeight','bold','Interpreter','none');
text(0.75, 0.15, {'Loading','dominated'},'Units','normalized',...
    'FontSize',8,'Color',cmB(end,:),'FontWeight','bold','Interpreter','none');

xlabel('Time $t$ [h]','Interpreter','latex','FontSize',fs_ax);
ylabel('$L_\mathrm{frac}$ [mm]','Interpreter','latex','FontSize',fs_ax);
title('Group B: Crack length evolution — $u_\mathrm{total}$ sweep','FontSize',fs_ax,...
    'FontWeight','normal','Interpreter','latex');
legend('Location','southeast','FontSize',fs_leg,'Interpreter','latex');
xlim([0 base.tmax/3600]); ylim([0 11]);
set(gca,'FontSize',fs_ax-1);
pub_fmt(fig12, figdir, 'Fig12_GroupB_LFrac');

% =========================================================================
%  FIG 13 — Group B: σ_H + C_L 场云图（3 个 u，起裂时刻）
% =========================================================================
idx_u = [1, 3, 6];   % small/mid/large u
u_labels = {'Small: $u=0.015$ mm ($\Lambda=0.12$)',...
            'Mid: $u=0.040$ mm ($\Lambda=0.33$)',...
            'Large: $u=0.300$ mm ($\Lambda=2.45$)'};

fig13 = figure('Name','Fig13_GroupB_Contour','Position',[50 50 1200 620],...
    'Color','w','PaperPositionMode','auto');

for k = 1:3
    i  = idx_u(k);
    u  = sweepB.u_vec(i);
    folder = char(fullfile(outroot,sprintf('GroupB_u/u_%s',sci2str(u))));
    fn_phys = char(fullfile(folder,'end_physics.mat'));
    if ~exist(fn_phys,'file'), continue; end
    d_phys = load(fn_phys,'mesh','physics');
    mesh   = d_phys.mesh;
    physics= d_phys.physics;

    % σ_H 场
    ax_s = subplot(2,3,k);
    draw_IP_field_ax(physics, mesh, 'sh', ax_s);
    vals = get_field_range(ax_s);
    mx = max(abs(vals))/1e6;
    colormap(ax_s, redblue(256));
    clim([-mx mx]); axis equal tight off;
    cb = colorbar('southoutside'); cb.Label.String = '\sigma_H [MPa]';
    title(ax_s, u_labels{k},'Interpreter','latex','FontSize',9,'FontWeight','normal');

    % C_L 场
    ax_c = subplot(2,3,k+3);
    draw_nodal_field_ax(physics, mesh, 'CL', ax_c);
    colormap(ax_c, parula(256));
    clim([0 base.CL0]); axis equal tight off;
    cb = colorbar('southoutside'); cb.Label.String = 'C_L [mol m^{-3}]';
end

annotation(fig13,'textbox',[0.01 0.55 0.06 0.08],'String','$\sigma_H$',...
    'Interpreter','latex','FontSize',11,'EdgeColor','none','Rotation',90);
annotation(fig13,'textbox',[0.01 0.05 0.06 0.08],'String','$C_L$',...
    'Interpreter','latex','FontSize',11,'EdgeColor','none','Rotation',90);
sgtitle('Group B: Hydrostatic stress and hydrogen concentration at crack initiation',...
    'FontSize',11,'Interpreter','latex');
pub_fmt(fig13, figdir, 'Fig13_GroupB_Contour');

% =========================================================================
%  FIG 14 — 扩散前沿分析（双纵轴）
% =========================================================================
fig14 = figure('Name','Fig14_DiffusionFront','Position',[50 50 780 500],...
    'Color','w','PaperPositionMode','auto');

idx_rep = [nA, round(nA/2), 1];
cols3   = {[0.8 0.15 0.15]; [0.10 0.55 0.20]; [0.18 0.35 0.75]};
lab3    = {'$D_L=10^{-8}$ ($\Lambda=0.02$)';...
           '$D_L=3\times10^{-10}$ ($\Lambda=0.57$)';...
           '$D_L=10^{-11}$ ($\Lambda=17.96$)'};

yyaxis left; hold on;
for k = 1:3
    i = idx_rep(k);
    if ~isempty(A.ddv{i})
        plot(A.tvec{i}/3600, A.ddv{i}*1e3,'-','Color',cols3{k},...
            'LineWidth',2.2,'DisplayName',['$\delta_{\rm diff}$: ' lab3{k}]);
    end
end
yline(base.l/2*1e3,'k--','LineWidth',2,...
    'Label','$\ell/2 = 0.125$ mm','Interpreter','latex',...
    'LabelVerticalAlignment','bottom','FontSize',9);
ylabel('$\delta_{\rm diff} = \sqrt{D_L t}$ [mm]','Interpreter','latex','FontSize',fs_ax);
ax_l = gca; ax_l.YColor = [0.12 0.12 0.65];

yyaxis right; hold on;
for k = 1:3
    i = idx_rep(k);
    if ~isempty(A.LFv{i})
        plot(A.tvec{i}/3600, A.LFv{i}*1e3,'--','Color',cols3{k},...
            'LineWidth',1.8,'DisplayName',['$L_{\rm frac}$: ' lab3{k}]);
    end
    % 标注起裂时刻竖线
    if ~isnan(A.t_crack(i))
        xline(A.t_crack(i)/3600,':','Color',cols3{k},'LineWidth',1.2,...
            'HandleVisibility','off');
        % 标注孵化期（仅对中速）
        if k==2
            % δ_diff到达ℓ/2的时刻
            t_arr = (base.l/2)^2 / A.DL(i);
            t_inc = A.t_crack(i) - t_arr;
            if t_inc > 0
                xspan = [t_arr/3600, A.t_crack(i)/3600];
                yspan = [2.2 2.2];
                annotation(fig14,'doublearrow',...
                    [xspan(1)/xlim_max, xspan(2)/xlim_max],[0.72 0.72]);
                text(mean(xspan), 1.6,'Incubation period','FontSize',8,...
                    'HorizontalAlignment','center','Color',cols3{k},...
                    'Interpreter','none');
            end
        end
    end
end
yline(Lfrac_init*1e3,':','Color',[0.7 0.7 0.7],'LineWidth',1,...
    'Label','$a_0$','Interpreter','latex','FontSize',8);
ylabel('$L_{\rm frac}$ [mm]','Interpreter','latex','FontSize',fs_ax);
ax_r = gca; ax_r.YColor = [0.75 0.25 0.10];

xlabel('Time $t$ [h]','Interpreter','latex','FontSize',fs_ax);
title({'Diffusion front $\delta_{\rm diff}$ (solid) vs crack length $L_{\rm frac}$ (dashed)',...
    'Vertical dotted lines = $t_{\rm crack}$'},...
    'Interpreter','latex','FontSize',fs_ax,'FontWeight','normal');
legend('Location','best','FontSize',fs_leg-1,'Interpreter','latex','NumColumns',2);
xlim([0 base.tmax/3600]);
xlim_max = base.tmax/3600;
set(gca,'FontSize',fs_ax-1);
pub_fmt(fig14, figdir, 'Fig14_DiffusionFront');

% =========================================================================
%  FIG 15 — Competition Map（核心图）
% =========================================================================
fig15 = figure('Name','Fig15_CompetitionMap','Position',[50 50 820 500],...
    'Color','w','PaperPositionMode','auto');

% 左图：t_crack vs Lambda
subplot(1,2,1); hold on; grid on; box on;

% 三区间背景色带
xl_all = [min([A.Lam B.Lam])*0.6, max([A.Lam B.Lam])*2];
patch([xl_all(1) 0.1 0.1 xl_all(1)],[0 0 12 12],[0.75 0.88 1.0],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');   % 扩散主导（蓝）
patch([0.1 3 3 0.1],[0 0 12 12],[1.0 1.0 0.80],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');   % 竞争区（黄）
patch([3 xl_all(2) xl_all(2) 3],[0 0 12 12],[1.0 0.85 0.85],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');   % 加载主导（红）

okA = ~isnan(A.t_crack);
okB = ~isnan(B.t_crack);
if any(okA)
    plot(A.Lam(okA), A.t_crack(okA)/3600,'o-','Color',blueA,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',blueA,...
        'DisplayName','Group A (vary $D_L$, fixed $u$)');
end
if any(okB)
    plot(B.Lam(okB), B.t_crack(okB)/3600,'s--','Color',orangeB,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',orangeB,...
        'DisplayName','Group B (vary $u$, fixed $D_L$)');
end
if ~isnan(ref.t_crack)
    yline(ref.t_crack/3600,'--','Color',gray0,'LineWidth',1.8,...
        'Label','No-H baseline ($t_\mathrm{crack}^\mathrm{noH}$)',...
        'Interpreter','latex','LabelVerticalAlignment','bottom','FontSize',8);
end
xline(1,'k:','LineWidth',1.5,'Label','$\Lambda=1$','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',9);

% 交叉点标注
text(0.18, 2.35,['$\Lambda\approx0.18$' newline '$t_\mathrm{crack}\approx2.2$ h'],...
    'Interpreter','latex','FontSize',8.5,'HorizontalAlignment','center',...
    'BackgroundColor','w','EdgeColor',[0.5 0.5 0.5]);

% 区间标签
text(0.035, 0.7,'Diffusion-limited','FontSize',8,'Color',[0.2 0.35 0.7],...
    'Rotation',90,'FontWeight','bold','Interpreter','none');
text(0.4, 0.7,'Competition-controlled','FontSize',8,'Color',[0.7 0.6 0],...
    'Rotation',90,'FontWeight','bold','Interpreter','none');
text(5, 0.7,'Loading-dominated','FontSize',8,'Color',[0.7 0.2 0.2],...
    'Rotation',90,'FontWeight','bold','Interpreter','none');

set(gca,'XScale','log','FontSize',fs_ax-1);
xlabel('$\Lambda = \tau_D/\tau_\sigma$','Interpreter','latex','FontSize',fs_ax);
ylabel('Initiation time $t_\mathrm{crack}$ [h]','Interpreter','latex','FontSize',fs_ax);
title('Competition map: $t_\mathrm{crack}$ vs $\Lambda$','Interpreter','latex',...
    'FontSize',fs_ax,'FontWeight','normal');
legend('Location','best','FontSize',fs_leg,'Interpreter','latex');
xlim(xl_all);

% 右图：L_frac at crack vs Lambda
subplot(1,2,2); hold on; grid on; box on;
patch([xl_all(1) 0.1 0.1 xl_all(1)],[4 4 12 12],[0.75 0.88 1.0],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');
patch([0.1 3 3 0.1],[4 4 12 12],[1.0 1.0 0.80],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');
patch([3 xl_all(2) xl_all(2) 3],[4 4 12 12],[1.0 0.85 0.85],...
    'EdgeColor','none','FaceAlpha',0.3,'HandleVisibility','off');

okA2 = okA & ~isnan(A.LF_at_crack);
okB2 = okB & ~isnan(B.LF_at_crack);
if any(okA2)
    plot(A.Lam(okA2), A.LF_at_crack(okA2)*1e3,'o-','Color',blueA,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',blueA,...
        'DisplayName','Group A (at $t_\mathrm{crack}$)');
end
if any(okB2)
    plot(B.Lam(okB2), B.LF_at_crack(okB2)*1e3,'s--','Color',orangeB,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',orangeB,...
        'DisplayName','Group B (at $t_\mathrm{crack}$)');
    plot(B.Lam(okB), B.LF_end(okB)*1e3,'s:','Color',orangeB,...
        'LineWidth',1.2,'MarkerSize',4,...
        'DisplayName','Group B (final $t_\mathrm{max}$)');
end
if ~isnan(ref.LF_end)
    yline(ref.LF_end*1e3,'--','Color',gray0,'LineWidth',1.8,...
        'Label','No-H baseline (GDegrade=0)','Interpreter','none',...
        'LabelVerticalAlignment','bottom','FontSize',8);
end
xline(1,'k:','LineWidth',1.5);

set(gca,'XScale','log','FontSize',fs_ax-1);
xlabel('$\Lambda = \tau_D/\tau_\sigma$','Interpreter','latex','FontSize',fs_ax);
ylabel('$L_\mathrm{frac}$ [mm]','Interpreter','latex','FontSize',fs_ax);
title('Crack length at initiation and at $t_\mathrm{max}$','Interpreter','latex',...
    'FontSize',fs_ax,'FontWeight','normal');
legend('Location','best','FontSize',fs_leg,'Interpreter','latex');
xlim(xl_all);

pub_fmt(fig15, figdir, 'Fig15_CompetitionMap');

% =========================================================================
%  FIG 16 — 归一化竞争图（t_crack / t_crack^noH vs Λ）
% =========================================================================
fig16 = figure('Name','Fig16_NormCompetitionMap','Position',[50 50 620 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

t_noH = ref.t_crack;
if isnan(t_noH), t_noH = 3.0*3600; end

patch([xl_all(1) 0.1 0.1 xl_all(1)],[0 0 1.5 1.5],[0.75 0.88 1.0],...
    'EdgeColor','none','FaceAlpha',0.3);
patch([0.1 3 3 0.1],[0 0 1.5 1.5],[1.0 1.0 0.80],...
    'EdgeColor','none','FaceAlpha',0.3);
patch([3 xl_all(2) xl_all(2) 3],[0 0 1.5 1.5],[1.0 0.85 0.85],...
    'EdgeColor','none','FaceAlpha',0.3);

if any(okA)
    plot(A.Lam(okA), A.t_crack(okA)/t_noH,'o-','Color',blueA,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',blueA,...
        'DisplayName','Group A');
end
if any(okB)
    plot(B.Lam(okB), B.t_crack(okB)/t_noH,'s--','Color',orangeB,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',orangeB,...
        'DisplayName','Group B');
end
yline(1.0,'--','Color',gray0,'LineWidth',1.8,...
    'Label','No-H baseline','LabelVerticalAlignment','top','FontSize',9);
xline(1,'k:','LineWidth',1.5,'Label','$\Lambda=1$','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',9);

% 理论渐近线标注
text(0.025, 0.52,'Diffusion-limited\n plateau','FontSize',8,...
    'Color',[0.2 0.35 0.7],'FontWeight','bold','Interpreter','none');
text(15, 0.92,'Loading-dominated\n asymptote','FontSize',8,...
    'Color',[0.7 0.2 0.2],'FontWeight','bold','Interpreter','none');

set(gca,'XScale','log','FontSize',fs_ax-1);
xlabel('$\Lambda = \tau_D/\tau_\sigma$','Interpreter','latex','FontSize',fs_ax);
ylabel('$t_\mathrm{crack}/t_\mathrm{crack}^\mathrm{noH}$','Interpreter','latex','FontSize',fs_ax);
title('Normalised competition map','Interpreter','latex','FontSize',fs_ax,'FontWeight','normal');
legend('Location','best','FontSize',fs_leg,'Interpreter','latex');
xlim(xl_all); ylim([0.4 1.3]);
pub_fmt(fig16, figdir, 'Fig16_NormCompetitionMap');

% =========================================================================
%  FIG 17 — 最终裂纹长度 vs Λ
% =========================================================================
fig17 = figure('Name','Fig17_LFracEnd_Lambda','Position',[50 50 620 440],...
    'Color','w','PaperPositionMode','auto');
hold on; grid on; box on;

patch([xl_all(1) 0.1 0.1 xl_all(1)],[4 4 12 12],[0.75 0.88 1.0],...
    'EdgeColor','none','FaceAlpha',0.3);
patch([0.1 3 3 0.1],[4 4 12 12],[1.0 1.0 0.80],...
    'EdgeColor','none','FaceAlpha',0.3);
patch([3 xl_all(2) xl_all(2) 3],[4 4 12 12],[1.0 0.85 0.85],...
    'EdgeColor','none','FaceAlpha',0.3);

if any(okA)
    plot(A.Lam(okA), A.LF_end(okA)*1e3,'o-','Color',blueA,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',blueA,...
        'DisplayName','Group A ($L_{\rm frac,end}$)');
end
if any(okB)
    plot(B.Lam(okB), B.LF_end(okB)*1e3,'s--','Color',orangeB,...
        'LineWidth',2,'MarkerSize',ms,'MarkerFaceColor',orangeB,...
        'DisplayName','Group B ($L_{\rm frac,end}$)');
end
if ~isnan(ref.LF_end)
    yline(ref.LF_end*1e3,'--','Color',gray0,'LineWidth',1.8,...
        'Label','No-H baseline','LabelVerticalAlignment','top','FontSize',9);
end
xline(1,'k:','LineWidth',1.5,'Label','$\Lambda=1$','Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',9);

% 注释：组A平台
text(0.5, A.LF_end(end)*1e3 + 0.25,...
    sprintf('Group A plateau $\\approx$ %.1f mm ($\\pm$%.0f%%)',...
    mean(A.LF_end(okA))*1e3, ...
    range(A.LF_end(okA))/mean(A.LF_end(okA))*50),...
    'Interpreter','latex','FontSize',8.5,'Color',blueA,...
    'HorizontalAlignment','center');

set(gca,'XScale','log','FontSize',fs_ax-1);
xlabel('$\Lambda = \tau_D/\tau_\sigma$','Interpreter','latex','FontSize',fs_ax);
ylabel('$L_{\rm frac,end}$ at $t = t_{\rm max}$ [mm]','Interpreter','latex','FontSize',fs_ax);
title('Final crack length vs competition number','Interpreter','latex',...
    'FontSize',fs_ax,'FontWeight','normal');
legend('Location','best','FontSize',fs_leg,'Interpreter','latex');
xlim(xl_all); ylim([4 12]);
pub_fmt(fig17, figdir, 'Fig17_LFracEnd_Lambda');

% =========================================================================
%  FIG 18 — Gc 退化函数图（理论曲线，无需仿真数据）
% =========================================================================
fig18 = figure('Name','Fig18_DegradationFunction','Position',[50 50 900 400],...
    'Color','w','PaperPositionMode','auto');

% 左图：θ_L vs C_L
CL_range = linspace(0, 200, 500);   % mol/m^3
R_gas = 8.314; T_K = 293.15;
theta_L = (CL_range/base.NL) ./ (CL_range/base.NL + exp(-base.gb/(R_gas*T_K)));

subplot(1,3,1); hold on; grid on; box on;
plot(CL_range, theta_L, 'b-','LineWidth',2,'DisplayName','$\theta_L(C_L)$');
xline(base.CL0,'r--','LineWidth',1.5,...
    'Label',sprintf('$C_{L0}=%g$',base.CL0),'Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',8.5);
yline(0.917,'--','Color',[0.5 0.5 0.5],'LineWidth',1,'Label','0.917',...
    'LabelHorizontalAlignment','right','FontSize',8);
xlabel('$C_L$ [mol m$^{-3}$]','Interpreter','latex','FontSize',fs_ax);
ylabel('$\theta_L$ [—]','Interpreter','latex','FontSize',fs_ax);
title('Oriani lattice occupancy','Interpreter','latex','FontSize',fs_ax,'FontWeight','normal');
set(gca,'FontSize',fs_ax-1); ylim([0 1.05]);
text(base.CL0+5, theta_L(find(CL_range>=base.CL0,1))-0.08,...
    sprintf('$\\theta_L=%.3f$',0.917),'Interpreter','latex','FontSize',8.5,'Color','r');

% 中图：Gc/Gc0 vs C_L
Gc_norm = 1 - base.GDegrade * theta_L;
subplot(1,3,2); hold on; grid on; box on;
yyaxis left;
plot(CL_range, Gc_norm, 'b-','LineWidth',2,'DisplayName','$G_c/G_c^0$');
yline(1-base.GDegrade*0.917,'--','Color',[0.5 0.5 0.5],'LineWidth',1,...
    'Label',sprintf('%.3f',1-base.GDegrade*0.917),'LabelHorizontalAlignment','right','FontSize',8);
ylabel('$G_c/G_c^0$ [—]','Interpreter','latex','FontSize',fs_ax);
ax2l = gca; ax2l.YColor = 'b';

yyaxis right;
sigma_c_norm = sqrt(Gc_norm);   % sigma_c \propto sqrt(Gc)
plot(CL_range, sigma_c_norm, 'r--','LineWidth',2,'DisplayName','$\sigma_c/\sigma_c^0$');
yline(sqrt(1-base.GDegrade*0.917),'--','Color',[0.8 0.3 0.3],'LineWidth',1,...
    'Label',sprintf('%.3f',sqrt(1-base.GDegrade*0.917)),'LabelHorizontalAlignment','right','FontSize',8);
ylabel('$\sigma_c/\sigma_c^0$ [—]','Interpreter','latex','FontSize',fs_ax);
ax2r = gca; ax2r.YColor = 'r';

xline(base.CL0,'r--','LineWidth',1.5,...
    'Label',sprintf('$C_{L0}=%g$',base.CL0),'Interpreter','latex',...
    'LabelVerticalAlignment','top','FontSize',8.5);
xlabel('$C_L$ [mol m$^{-3}$]','Interpreter','latex','FontSize',fs_ax);
title('Fracture property degradation','Interpreter','latex','FontSize',fs_ax,'FontWeight','normal');
legend('$G_c/G_c^0$','$\sigma_c/\sigma_c^0$','Location','northeast','FontSize',fs_leg,'Interpreter','latex');
set(gca,'FontSize',fs_ax-1);

% 右图：工作点示意（条形图）
subplot(1,3,3); hold on; box on;
vals_bar = [base.Gc, base.Gc*(1-base.GDegrade*0.917); ...
            base.sigma_c/1e6, base.sigma_c*sqrt(1-base.GDegrade*0.917)/1e6];
b = bar(1:2, vals_bar, 'grouped');
b(1).FaceColor = [0.7 0.85 1.0]; b(1).EdgeColor = 'b';
b(2).FaceColor = [1.0 0.75 0.75]; b(2).EdgeColor = 'r';
set(gca,'XTickLabel',{'$G_c$ [J m$^{-2}$]','$\sigma_c$ [MPa]'},...
    'TickLabelInterpreter','latex','FontSize',fs_ax-1);
legend({'H-free','H-saturated ($C_{L0}=50$ mol m$^{-3}$)'},...
    'Interpreter','latex','FontSize',fs_leg,'Location','north');
text(0.7, base.Gc+2,sprintf('%.0f',base.Gc),'FontSize',9,'Color','b','FontWeight','bold');
text(1.1, base.Gc*(1-base.GDegrade*0.917)+0.3,...
    sprintf('%.1f (−%.0f%%)',base.Gc*(1-base.GDegrade*0.917),base.GDegrade*0.917*100),...
    'FontSize',8.5,'Color','r','FontWeight','bold');
text(1.7, base.sigma_c/1e6+2,sprintf('%.1f',base.sigma_c/1e6),'FontSize',9,'Color','b','FontWeight','bold');
text(2.1, base.sigma_c*sqrt(1-base.GDegrade*0.917)/1e6+1,...
    sprintf('%.1f (−%.0f%%)',base.sigma_c*sqrt(1-base.GDegrade*0.917)/1e6,...
    (1-sqrt(1-base.GDegrade*0.917))*100),...
    'FontSize',8.5,'Color','r','FontWeight','bold');
ylabel('Property value','FontSize',fs_ax); grid on;
title('Working point at $C_{L0}=50$ mol m$^{-3}$','Interpreter','latex',...
    'FontSize',fs_ax,'FontWeight','normal');

sgtitle('$G_c$ degradation function (HEDE mechanism, Eq. 3)',...
    'Interpreter','latex','FontSize',11);
pub_fmt(fig18, figdir, 'Fig18_DegradationFunction');

fprintf('\n=== 所有图片已保存至 %s ===\n', figdir);
end

% =========================================================================
%  辅助函数
% =========================================================================

function draw_nodal_field_ax(physics, mesh, dof_name, ax)
    axes(ax); cla; hold on;
    try
        [dofTypes, dofSteps] = physics.dofSpace.getDofType({'dx','dy',dof_name});
    catch
        return;
    end
    for g = 1:length(mesh.Elementgroups)
        if mesh.Elementgroups{g}.name ~= "Internal", continue; end
        if mesh.Elementgroups{g}.type ~= "Q9",       continue; end
        nEl   = size(mesh.Elementgroups{g}.Elems, 1);
        order = [1 3 9 7];
        X = zeros(nEl,4); Y = zeros(nEl,4); Z = zeros(nEl,4);
        for el = 1:nEl
            elnodes = mesh.Elementgroups{g}.Elems(el,:);
            zdofs   = physics.dofSpace.getDofIndices(dofTypes(3), elnodes);
            X(el,:) = mesh.Nodes(elnodes(order),1)*1e3;
            Y(el,:) = mesh.Nodes(elnodes(order),2)*1e3;
            Z(el,:) = physics.StateVec{dofSteps(3)}(zdofs(order));
        end
        patch(X',Y',Z',Z','EdgeColor','none','FaceColor','interp');
    end
end

function draw_IP_field_ax(physics, mesh, var_name, ax)
    axes(ax); cla; hold on;
    for g = 1:length(mesh.Elementgroups)
        if mesh.Elementgroups{g}.name ~= "Internal", continue; end
        nEl   = size(mesh.Elementgroups{g}.Elems, 1);
        x_all = []; y_all = []; z_all = [];
        for el = 1:nEl
            IPvar = physics.Request_Info(var_name, el, "Interior");
            xy    = mesh.getIPCoords(g, el);
            x_all = [x_all, xy(1,:)];
            y_all = [y_all, xy(2,:)];
            z_all = [z_all, IPvar(:)'];
        end
        xlims = [min(x_all) max(x_all)];
        ylims = [min(y_all) max(y_all)];
        [xi,yi] = meshgrid(linspace(xlims(1),xlims(2),150),...
                           linspace(ylims(1),ylims(2),300));
        zi = griddata(x_all, y_all, z_all, xi, yi, 'linear');
        s  = pcolor(ax, xi*1e3, yi*1e3, zi/1e6);
        s.EdgeColor = 'none';
    end
end

function vals = get_field_range(ax)
    ch = get(ax,'Children');
    vals = [];
    for k = 1:length(ch)
        if isprop(ch(k),'CData')
            cd = ch(k).CData(:);
            vals = [vals; cd(isfinite(cd))];
        end
    end
    if isempty(vals), vals = [-1;1]; end
end

function cmap = redblue(n)
    r = [linspace(0,1,n/2), ones(1,n/2)]';
    g = [linspace(0,1,n/2), linspace(1,0,n/2)]';
    b = [ones(1,n/2), linspace(1,0,n/2)]';
    cmap = [r g b];
end

function pub_fmt(fig, figdir, basename)
%PUB_FMT  保存论文级图片（PNG 300dpi + EPS矢量）
    set(fig,'PaperPositionMode','auto');
    fn_png = char(fullfile(figdir,[basename,'.png']));
    fn_eps = char(fullfile(figdir,[basename,'.eps']));
    print(fig, fn_png, '-dpng', '-r300');
    print(fig, fn_eps, '-depsc2', '-r300');
    fprintf('  saved: %s\n', basename);
end

function s = sci2str(v)
    s = strrep(sprintf('%.2e',v),'+','');
    s = strrep(s,'.00','');
end
