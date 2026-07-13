function run_competition_sweep()
% RUN_COMPETITION_SWEEP
%   鑷姩鍖栧弬鏁版壂鎻忚剼鏈細鐮旂┒姘㈡墿鏁ｉ€熺巼涓庡簲鍔涘姞杞介€熺巼涔嬮棿鐨勭珵浜夋満鍒?
%
%   鏃犻噺绾茬珵浜夋暟 Lambda = tau_D / tau_sigma
%     tau_D   = Ly^2 / DL          (姘㈡墿鏁ｇ┛瓒婅瘯鏍风壒寰佹椂闂?
%     tau_sigma = sigma_c / sigma_dot  (搴斿姏杈惧埌涓寸晫鍊兼墍闇€鏃堕棿)
%   Lambda << 1 鈫?鎵╂暎涓诲锛屾阿鍏呭垎瀵岄泦鍚庡啀寮€瑁?
%   Lambda ~  1 鈫?绔炰簤鍖猴紝姘㈣剢鏁忔劅鎬ф渶寮?
%   Lambda >> 1 鈫?鍔犺浇涓诲锛屾帴杩戞棤姘㈢函鍔涘鏂
%
%   鎵弿绛栫暐锛?
%     缁?A锛氬浐瀹氬姞杞戒綅绉?u_total锛屾壂鎻忔墿鏁ｇ郴鏁?DL锛堟敼鍙?tau_D锛?
%           宸紓浣撶幇鍦ㄨ捣瑁傛椂闂达紙姝ｆ枩鐜囷細DL鈫?鈫?螞鈫?鈫?鏃╁紑瑁傦級
%     缁?B锛氬浐瀹?DL锛屾壂鎻忓姞杞戒綅绉?u_total锛堟敼鍙?tau_sigma锛?
%           宸紓浣撶幇鍦ㄨ缂濇墿灞曟娆★紙璐熸枩鐜囷細u鈫?鈫?螞鈫?鈫?鏃╁紑瑁傦級
%     缁?C锛氬熀鍑嗗鐓э紙鏃犳阿锛孏Degrade = 0锛?
%
%   浣跨敤鏂规硶锛?
%     鐩存帴杩愯: run_competition_sweep()
%     鍙窇閮ㄥ垎缁? 鍦ㄤ笅鏂?RUN_FLAGS 涓缃紑鍏?
%     鍚庡鐞嗗凡鏈夌粨鏋? 灏?RUN_SIMS 鏀逛负 false
%
%   杈撳嚭鐩綍缁撴瀯锛?
%     ./Results_Sweep/GroupA_DL/  鈫?鍚?DL 绠椾緥缁撴灉
%     ./Results_Sweep/GroupB_u/   鈫?鍚?u_total 绠椾緥缁撴灉
%     ./Results_Sweep/GroupC_ref/ 鈫?鏃犳阿鍩哄噯缁撴灉
%     ./Results_Sweep/summary.mat 鈫?姹囨€绘暟鎹?
%     ./Results_Sweep/figures/    鈫?鑷姩鐢熸垚鍥剧墖

% =========================================================================
%  鈶?鐢ㄦ埛閰嶇疆鍖?
% =========================================================================

%--- 杩愯寮€鍏?---
RUN_SIMS      = true;   % GitHub default: run all paper cases from scratch
RUN_GROUP_A   = true;
RUN_GROUP_B   = true;
RUN_GROUP_C   = true;
PLOT_REALTIME = false;

%--- 寮哄埗閲嶆柊璁＄畻寮€鍏?---
FORCE_RERUN_A = true;
FORCE_RERUN_B = true;
FORCE_RERUN_C = true;

%--- 缃戞牸鍙傛暟 ---
base.Lx       = 5e-3;     % 璇曟牱瀹藉害 [m]
base.Ly       = 50e-3;    % 璇曟牱楂樺害 [m]
base.Nx       = 25;
base.Ny       = 250;
base.l        = 0.25e-3;  % 鐩稿満闀垮害灏哄害 [m]
base.ipcount1D = 4;

%--- 鐗╃悊鍙傛暟 ---
base.young    = 200e9;
base.poisson  = 0.3;
base.kmin     = 1e-10;
% Gc = 50 J/m^2锛孉T2鍏紡: sigma_c = sqrt(3*E*Gc/(8*l)) = 122 MPa锛宔ps_c = 6.12e-4
% 姘㈤檷瑙ｅ悗(CL0=50, theta=0.917): Gc_eff=8.7 J/m^2, eps_c_H=2.56e-4
% 鏈夋晥绐楀彛: [eps_c_H, eps_c]*Ly = [0.013, 0.031] mm 鈫?鍙栦腑鐐?u=0.022mm
base.Gc       = 50;       % [J/m^2]锛岀洿鎺ユ寚瀹氾紙鍘熻嚜鍔ㄨ绠楀叕寮忕粰鍑?e7 J/m^2锛屽畬鍏ㄩ敊璇級
base.GDegrade = 0.9;
base.NL       = 1e6;
base.gb       = 30e3;
base.NT       = 1e2;

%--- 姘㈣竟鐣屾潯浠?---
base.CL0      = 50;       % [mol/m^3]锛屽乏杈圭晫 Dirichlet 姘㈡祿搴?

%--- 鏃堕棿鎺у埗 ---
% u_total=0.022mm, tmax=10h: eps_dot=1.22e-8/s锛堟瘮SSRT鎱?鍊嶏紝閫傚悎鑵愯殌鐤插姵宸ュ喌锛?
base.tmax     = 10 * 3600;  % [s]
base.dt_base  = 10;
base.DL_ref   = 1e-9;

%--- 姹傝В鍣?---
base.maxIt      = 100;
base.OuterLoops = 10;
base.Conv       = 1e-6;
base.nthreads   = 8;

%--- 鎵弿鍙傛暟 ---
% 缁凙锛氬浐瀹?u_total=0.022mm锛坋ps=4.4e-4锛屽湪 [eps_c_H, eps_c] 绐楀彛鍐咃級
%   鎵弿 DL 鈫?Lambda(L=3mm) 瑕嗙洊 [0.018, 18]锛屽畬鏁磋法瓒婁笁鍖洪棿
sweepA.DL_vec  = logspace(-11, -8, 9);
sweepA.u_total = 0.022e-3;   % [m]

% 缁凚锛氬浐瀹?DL=1e-9锛屾壂鎻?u_total 鈫?鏀瑰彉 tau_sigma
%
% 銆愪慨姝ｃ€戠Щ闄?u=0.010mm锛坋ps=2e-4 < eps_c_H=2.56e-4锛屽嵆浣挎阿瀹屽叏闄嶈В涔熷紑涓嶄簡瑁傦級
%   璁捐閫昏緫锛氬皬u=鎵╂暎涓诲锛堥渶绛夋阿绉疮锛夛紝澶=鍔犺浇涓诲锛堝姏瀛︿负涓伙紝姘㈠姞閫燂級
%   Lambda(L=3mm, DL=1e-9, tau_D=2.5h):
%     u=0.015mm: eps=3.0e-4, Lambda=0.12 [绐楀彛鍐咃紝鎵╂暎涓诲]
%     u=0.022mm: eps=4.4e-4, Lambda=0.18 [绐楀彛鍐咃紝涓庣粍A鐩稿悓]
%     u=0.040mm: eps=8.0e-4, Lambda=0.33 [绾姏瀛﹀彲寮€瑁傦紝鍔犺浇涓诲]
%     u=0.080mm: eps=1.6e-3, Lambda=0.65 [鍔犺浇涓诲]
%     u=0.150mm: eps=3.0e-3, Lambda=1.22 [瓒婅繃螞=1]
%     u=0.300mm: eps=6.0e-3, Lambda=2.45 [寮哄姞杞戒富瀵糫
sweepB.u_vec = [0.015e-3, 0.022e-3, 0.040e-3, 0.080e-3, 0.150e-3, 0.300e-3]; % [m]
sweepB.DL    = 1e-9;


% =========================================================================
%  鈶?鍒濆鍖?
% =========================================================================
addpath(genpath('./Models'))
addpath(genpath('./Shapes'))

outroot = './Results_Sweep';
figdir  = char(fullfile(outroot, 'figures'));
mkdir(outroot);
mkdir(figdir);

% 璁＄畻涓寸晫搴斿彉鍜岀壒寰佹椂闂?
% sigma_c 鐢?base.Gc 鐩存帴璁＄畻锛圓T2鍏紡锛?
base.sigma_c = sqrt(base.young * base.Gc * 3 / (8 * base.l));

% 銆愪慨姝ｃ€戠壒寰佹墿鏁ｉ暱搴?L = Lx - Lfrac_init
%   姘粠宸﹁竟鐣?x=0)姘村钩鎵╂暎锛岄缃缂濋暱搴?0.4*Lx锛岃缂濆皷绔埌鍙宠竟鐣?0.6*Lx
%   杩?mm鎵嶆槸姘?杩借刀"瑁傜紳鍓嶇闇€瑕佺┛瓒婄殑璺濈
base.L_diff   = base.Lx * (1 - 0.4);  % = 0.6*Lx = 3mm
base.tau_D_ref = base.L_diff^2 / base.DL_ref;

fprintf('\n=== 绔炰簤鏈哄埗鎵弿锛堝畬鏁寸増锛孲SRT宸ュ喌锛?==\n');
fprintf('璇曟牱: %.0fx%.0f mm | l=%.3f mm | tmax=%.0f h\n', ...
    base.Lx*1000, base.Ly*1000, base.l*1000, base.tmax/3600);
fprintf('鐗瑰緛鎵╂暎闀垮害 L=%.1fmm (=Lx-Lfrac_init, 姘㈠埌瑁傜紳灏栫璺濈)\n', base.L_diff*1e3);
fprintf('tau_D_ref = %.2e s = %.2f h  (DL=%.1e, L=%.1fmm)\n', ...
    base.tau_D_ref, base.tau_D_ref/3600, base.DL_ref, base.L_diff*1e3);
eps_dot_A = sweepA.u_total / base.Ly / base.tmax;
sigma_dot_A = base.young * eps_dot_A;
tau_sigma_A = base.sigma_c / sigma_dot_A;
fprintf('缁凙鍔犺浇: eps_dot=%.1e/s (SSRT鏍囧噯=1e-7/s), tau_sigma=%.2fh\n', ...
    eps_dot_A, tau_sigma_A/3600);
fprintf('缁凙 Lambda鑼冨洿 (L=%.1fmm):\n', base.L_diff*1e3);
for DL_i = [sweepA.DL_vec(1), sweepA.DL_vec(round(end/2)), sweepA.DL_vec(end)]
    tD = base.L_diff^2 / DL_i;
    fprintf('  DL=%.0e: tau_D=%.2fh, Lambda=%.3f\n', DL_i, tD/3600, tD/tau_sigma_A);
end

% 寮哄埗娓呴櫎鏃х紦瀛?
if FORCE_RERUN_A
    d = char(fullfile(outroot,'GroupA_DL'));
    if exist(d,'dir'), rmdir(d,'s'); fprintf('[娓呯紦瀛榏 鍒犻櫎鏃х粍A\n'); end
end
if FORCE_RERUN_B
    d = char(fullfile(outroot,'GroupB_u'));
    if exist(d,'dir'), rmdir(d,'s'); fprintf('[娓呯紦瀛榏 鍒犻櫎鏃х粍B\n'); end
end
if FORCE_RERUN_C
    d = char(fullfile(outroot,'GroupC_ref'));
    if exist(d,'dir'), rmdir(d,'s'); fprintf('[娓呯紦瀛榏 鍒犻櫎鏃х粍C\n'); end
end

% =========================================================================
%  鈶?杩愯浠跨湡
% =========================================================================
if RUN_SIMS

    % 鏋勫缓鎵€鏈夌畻渚嬬殑鍙傛暟鍒楄〃锛堢粺涓€璋冨害锛屾柟渚垮苟琛岋級
    all_cases = {};

    if RUN_GROUP_A
        for i = 1:length(sweepA.DL_vec)
            DL_i = sweepA.DL_vec(i);
            sigma_dot = base.young * (sweepA.u_total / base.Ly) / base.tmax;
            tau_sigma = base.sigma_c / sigma_dot;
            Lam = base.L_diff^2 / (DL_i * tau_sigma);
            p = base;
            p.DL        = DL_i;
            p.u_total   = sweepA.u_total;
            p.GDegrade  = base.GDegrade;
            p.savefolder = fullfile(outroot, sprintf('GroupA_DL/DL_%s', sci2str(DL_i)));
            p.label     = sprintf('A-%d DL=%.1e Lambda=%.3f', i, DL_i, Lam);
            all_cases{end+1} = p;
        end
    end
    if RUN_GROUP_B
        for i = 1:length(sweepB.u_vec)
            ui = sweepB.u_vec(i);
            sigma_dot = base.young * (ui / base.Ly) / base.tmax;
            tau_sigma = base.sigma_c / sigma_dot;
            Lam = base.tau_D_ref / tau_sigma;
            p = base;
            p.DL        = sweepB.DL;
            p.u_total   = ui;
            p.GDegrade  = base.GDegrade;
            p.savefolder = fullfile(outroot, sprintf('GroupB_u/u_%s', sci2str(ui)));
            p.label     = sprintf('B-%d u=%.1e Lambda=%.3f', i, ui, Lam);
            all_cases{end+1} = p;
        end
    end
    if RUN_GROUP_C
        p = base;
        p.DL        = base.DL_ref;
        p.u_total   = sweepA.u_total;
        p.GDegrade  = 0;
        p.savefolder = fullfile(outroot, 'GroupC_ref/noH');
        p.label     = 'C noH baseline';
        all_cases{end+1} = p;
    end

    n_cases = length(all_cases);
    fprintf('\n鍏?%d 涓畻渚嬪緟杩愯\n', n_cases);

    % ---- 绠椾緥绾у苟琛?----
    % 姣忎釜绠椾緥鍐呴儴宸叉湁鍗曞厓绾?parfor锛堢嚎绋嬫睜锛?
    % 绠椾緥涔嬮棿鐢ㄨ繘绋嬬骇 parpool 骞惰锛屾渶澶у寲澶氭牳鍒╃敤鐜?
    %
    % 鐢ㄦ硶锛?
    %   N_WORKERS = 1  鈫?涓茶锛堣皟璇曠敤锛屾垨鍗曟満鍐呭瓨涓嶅鏃讹級
    %   N_WORKERS = 4  鈫?4涓畻渚嬪悓鏃惰窇锛堥渶瑕?脳鍐呭瓨锛?
    %   N_WORKERS = 9  鈫?鎵€鏈夌粍A绠椾緥鍚屾椂璺戯紙鏈嶅姟鍣ㄦ帹鑽愶級
    %
    % 娉ㄦ剰锛氱畻渚嬪唴閮ㄧ殑 parfor(threads) 涓庡灞?parpool(processes) 涓嶈兘宓屽
    %   鈫?绠椾緥鍐呴儴鏀逛负鍗曠嚎绋嬶紝绠椾緥涔嬮棿鐢ㄨ繘绋嬪苟琛?
    %   鈫?鑻?N_WORKERS=1锛岀畻渚嬪唴閮ㄤ繚鐣?parfor(threads) 鍔犻€?
    N_WORKERS = 1;   % 鈫?鏍规嵁鏈哄櫒鏍告暟鍜屽唴瀛樿皟鏁?

    if N_WORKERS > 1
        % 杩涚▼绾у苟琛岋細绠椾緥涔嬮棿骞惰锛岀畻渚嬪唴閮ㄥ崟绾跨▼
        pool = parpool('Processes', N_WORKERS);
        parfor c = 1:n_cases
            params_c = all_cases{c};
            fprintf('\n>>> 鍚姩绠椾緥: %s\n', params_c.label);
            run_single_sim_fast(params_c, false, false);  % 鍏抽棴鍐呴儴parfor
        end
        delete(pool);
    else
        % 涓茶锛氱畻渚嬪唴閮ㄤ繚鐣?parfor(threads) 鍔犻€?
        delete(gcp('nocreate'));
        parpool('threads');
        for c = 1:n_cases
            params_c = all_cases{c};
            fprintf('\n>>> 杩愯绠椾緥: %s\n', params_c.label);
            run_single_sim_fast(params_c, false, true);   % 鍚敤鍐呴儴parfor
        end
    end

end

% =========================================================================
%  鈶?鍚庡鐞?
% =========================================================================
fprintf('\n=== 鍚庡鐞?===\n');
summary = postprocess_all(outroot, figdir, base, sweepA, sweepB);
save(char(fullfile(outroot,'summary.mat')), 'summary','base','sweepA','sweepB');
fprintf('姹囨€诲凡淇濆瓨: %s\n', fullfile(outroot,'summary.mat'));
fprintf('=== 瀹屾垚 ===\n\n');

end


% =========================================================================
%  鍗曠畻渚嬩豢鐪燂紙楂樻晥鐗堬級
%
%  涓夐」浼樺寲锛?
%  1. 绋€鐤忔柇鐐癸細浠呮瘡 CHECKPOINT_INTERVAL 姝ヤ繚瀛樹竴娆″畬鏁?physics 瀵硅薄
%              姣忔鍙拷鍔犲啓鍏ヨ交閲忔爣閲忥紙tvec/LFrac绛夛級锛岀鐩業O鍑忓皯90%+
%  2. 鑷€傚簲鏃堕棿姝ワ細姝ｅ父闃舵鎸囨暟澧為暱锛坉t*1.05^k锛夛紝妫€娴嬪埌瑁傜紳钀屽彂鍚?
%                  绔嬪埢鍒囨崲涓虹粏姝ワ紙dt_fine锛夛紝瑁傜紳绋冲畾鍚庢仮澶嶅闀?
%  3. 鍙€夊唴閮?parfor锛歶se_inner_par=true 鏃跺惎鐢ㄥ崟鍏冪骇骞惰锛堜覆琛屽灞傛椂鐢級
%                     use_inner_par=false 鏃剁鐢紙杩涚▼骞惰澶栧眰鏃剁敤锛岄伩鍏嶅祵濂楋級
% =========================================================================
function run_single_sim_fast(params, plot_realtime, use_inner_par)

    if nargin < 3, use_inner_par = true; end

    CHECKPOINT_INTERVAL = 20;   % 姣?0姝ヤ繚瀛樹竴娆″畬鏁存柇鐐?
    DT_GROWTH           = 1.05; % 姝ｅ父闃舵鏃堕棿姝ュ闀跨巼
    DT_GROWTH_FINE      = 1.02; % 瑁傜紳鎵╁睍闃舵锛堟參澧為暱锛?
    DT_FINE_STEPS       = 30;   % 妫€娴嬪埌璧疯鍚庝繚鎸佺粏姝ョ殑姝ユ暟
    MAX_DT_FACTOR       = 100;  % 鏈€澶ф椂闂存 = dt_base * MAX_DT_FACTOR

    savefolder = char(params.savefolder);
    mkdir(savefolder);
    sf = [savefolder, '/'];

    % 鏂偣妫€娴嬶細鎵炬渶杩戠殑瀹屾暣鏂偣鏂囦欢
    chk_files = dir(fullfile(savefolder, 'chk_*.mat'));
    scalar_file = fullfile(savefolder, 'scalars.mat');

    if ~isempty(chk_files)
        % 鎵剧紪鍙锋渶澶х殑鏂偣
        nums = cellfun(@(n) sscanf(n,'chk_%d.mat'), {chk_files.name});
        [restart_num, idx] = max(nums);
        chk_fn = fullfile(savefolder, chk_files(idx).name);
        fprintf('  浠庢柇鐐规 %d 缁х画 (%s)\n', restart_num, chk_files(idx).name);
        restart = true;
    else
        restart = false;
        restart_num = 0;
    end

    % 璁剧疆鍐呴儴骞惰
    if use_inner_par
        maxNumCompThreads(params.nthreads);
        delete(gcp('nocreate'));
        parpool('threads');
    else
        maxNumCompThreads(1);
    end

    if ~restart
        % ---- 缃戞牸 ----
        mi.type       = "Square";
        mi.Nx         = params.Nx;
        mi.Ny         = params.Ny;
        mi.Lx         = params.Lx;
        mi.Ly         = params.Ly;
        mi.ipcount1D  = params.ipcount1D;
        mi.zeroWeight = false;

        % DOF 绮剧畝锛氬幓鎺夊叏閮ㄧ數瑙ｈ川鍦猴紝鍙繚鐣?dx/dy/phi/CL锛?涓満锛寏75k DOF锛?
        % 姹傝В姝ワ細Step1=phi, Step2=dx+dy, Step3=CL
        di.dofs = {"dx", "dy", "phi", "CL"};
        di.Step = [2,    2,    1,     3  ];

        % 鏂鑳斤細鐩存帴浣跨敤 params.Gc锛堝凡鍦ㄩ厤缃尯鎸囧畾鍚堢悊鍊硷級
        % 涓嶅啀浣跨敤鍘熷鐨勮嚜鍔ㄨ绠楀叕寮忥紙璇ュ叕寮忕粰鍑?Gc=1e7 J/m2锛岀墿鐞嗕笂涓嶅悎鐞嗭級
        Gc = params.Gc;

        % 妯″瀷 1锛氱浉鍦烘崯浼?+ 鍔涘
        physics_in{1}.type     = "PhaseFieldDamage";
        physics_in{1}.Egroup   = "Internal";
        physics_in{1}.young    = params.young;
        physics_in{1}.poisson  = params.poisson;
        physics_in{1}.kmin     = params.kmin;
        physics_in{1}.l        = params.l;
        physics_in{1}.Gc       = Gc;
        physics_in{1}.GDegrade = params.GDegrade;
        physics_in{1}.NL       = params.NL;
        physics_in{1}.gb       = params.gb;

        % 妯″瀷 2锛氭櫠鏍兼阿鎵╂暎锛團ick + 搴斿姏姊害椹卞姩锛?
        physics_in{2}.type   = "HydrogenDiffusion";
        physics_in{2}.Egroup = "Internal";
        physics_in{2}.DL     = params.DL;
        physics_in{2}.NL     = params.NL;
        physics_in{2}.gb     = params.gb;
        physics_in{2}.NT     = params.NT;
        physics_in{2}.kmin   = params.kmin;

        % 杈圭晫鏉′欢
        physics_in{3}.type   = "Constrainer";   % 搴曡竟 dy=0
        physics_in{3}.Ngroup = "Bottom";
        physics_in{3}.dofs   = {"dy"};
        physics_in{3}.conVal = [0];

        physics_in{4}.type   = "Constrainer";   % 宸︿笅瑙?dx=0
        physics_in{4}.Ngroup = "LeftBottom";
        physics_in{4}.dofs   = {"dx"};
        physics_in{4}.conVal = [0];

        physics_in{5}.type   = "Constrainer";   % 椤惰竟 dy锛堟枩鍧★紝寰幆鍐呮洿鏂帮級
        physics_in{5}.Ngroup = "Top";
        physics_in{5}.dofs   = {"dy"};
        physics_in{5}.conVal = [0];

        physics_in{6}.type   = "Constrainer";   % 宸︿笂瑙?dx=0
        physics_in{6}.Ngroup = "LeftTop";
        physics_in{6}.dofs   = {"dx"};
        physics_in{6}.conVal = [0];

        % 妯″瀷 7锛欳L Dirichlet锛堟浛浠?PhaseFieldElectrolyte锛?
        % 宸﹁竟鐣屽浐瀹氭阿娴撳害 = CL0锛屾ā鎷熺ǔ鎬佽厫铓€/闃存瀬鍏呮阿鏉ユ簮
        % 蹇界暐 Nernst-Planck 鍜?Volmer-Heyrovsky 鐢靛寲瀛﹀姩鍔涘
        % 淇濈暀 Oriani 骞宠　鍜屾阿-Gc 鑰﹀悎锛岃仛鐒︾珵浜夋満鍒剁爺绌?
        physics_in{7}.type   = "Constrainer";
        physics_in{7}.Ngroup = "Left";
        physics_in{7}.dofs   = {"CL"};
        physics_in{7}.conVal = [params.CL0];


        si.maxIt          = params.maxIt;
        si.Conv           = params.Conv;
        si.tiny           = 1e-4;
        si.linesearch     = false;
        si.linesearchLims = [0.1 1];
        si.OuterLoops     = params.OuterLoops;

        mesh    = Mesh(mi);
        mesh.check();
        physics = Physics(mesh, physics_in, di);
        dt      = params.dt_base;
        physics.time = 0;
        solver  = Solver(physics, si);

        % 杞婚噺鏍囬噺鍘嗙▼锛堟瘡姝ヨ拷鍔狅紝涓嶅惈 physics 瀵硅薄锛?
        tvec           = 0;
        CL_vec         = 0;
        Cmax_vec       = 0;
        LFrac          = 0;
        diff_depth_vec = 0;
        CL_tip_vec     = 0;
        crack_initiated = false;
        t_crack         = NaN;
        fine_steps_left = 0;   % 鑷€傚簲姝ラ暱璁℃暟鍣?

        tmax = params.tmax;
        n_max = 100000;
        startstep = 1;

    else
        % 浠庢柇鐐瑰姞杞藉畬鏁?physics 瀵硅薄
        d = load(chk_fn, 'mesh','physics','solver','dt','tmax','n_max', ...
            'crack_initiated','t_crack','fine_steps_left');
        mesh    = d.mesh;
        physics = d.physics;
        solver  = d.solver;
        dt      = d.dt;
        tmax    = d.tmax;
        n_max   = d.n_max;
        crack_initiated = d.crack_initiated;
        t_crack         = d.t_crack;
        fine_steps_left = d.fine_steps_left;

        % 浠庢爣閲忔枃浠跺姞杞藉巻绋?
        ds = load(scalar_file, 'tvec','CL_vec','Cmax_vec','LFrac', ...
            'diff_depth_vec','CL_tip_vec');
        tvec           = ds.tvec;
        CL_vec         = ds.CL_vec;
        Cmax_vec       = ds.Cmax_vec;
        LFrac          = ds.LFrac;
        diff_depth_vec = ds.diff_depth_vec;
        CL_tip_vec     = ds.CL_tip_vec;

        startstep = restart_num + 1;
    end

    dt_max = params.dt_base * MAX_DT_FACTOR;
    tmr = tic;

    for tstep = startstep:n_max

        % ---- 鑷€傚簲鏃堕棿姝?----
        if fine_steps_left > 0
            growth = DT_GROWTH_FINE;
            fine_steps_left = fine_steps_left - 1;
        else
            growth = DT_GROWTH;
        end
        physics.dt = min(dt * growth^(tstep - startstep), dt_max);
        if tstep == startstep, physics.dt = dt; end  % 鏂偣閲嶅惎鏃剁敤淇濆瓨鐨刣t

        % 鏂滃潯鍔犺浇
        u_ramp = params.u_total * min(1.0, physics.time / params.tmax);
        physics.models{5}.conVal = [u_ramp];

        solver.Solve();
        physics.time = physics.time + physics.dt;
        dt = physics.dt;

        % ---- 璁板綍鏍囬噺锛堣交閲忥紝姣忔锛?----
        tvec(end+1)     = tvec(end) + physics.dt;
        CL_vec(end+1)   = physics.models{2}.CL_int ./ mesh.Area(1);
        Cmax_vec(end+1) = physics.models{2}.CL_max;
        if isempty(physics.models{1}.LFrac)
            LFrac(end+1) = 0;
        else
            LFrac(end+1) = physics.models{1}.LFrac;
        end
        diff_depth_vec(end+1) = sqrt(params.DL * physics.time);
        CL_tip_vec(end+1)     = physics.models{2}.CL_max;

        fprintf('  Step %d | t=%.2fs | dt=%.2fs | LFrac=%.4fmm\n', ...
            tstep, physics.time, physics.dt, LFrac(end)*1e3);

        % ---- 璧疯妫€娴?+ 鑷€傚簲缁嗘 ----
        if ~crack_initiated && length(LFrac) > 2
            if LFrac(end) > LFrac(2) + params.l
                crack_initiated = true;
                t_crack = physics.time;
                fine_steps_left = DT_FINE_STEPS;  % 鍒囨崲鍒扮粏姝ユ崟鎹夋墿灞曡繃绋?
                fprintf('  *** 璧疯! t_crack=%.2fs (%.4fh)  鈫?鍒囨崲缁嗘 ***\n', ...
                    t_crack, t_crack/3600);
            end
        end

        % ---- 绋€鐤忔柇鐐逛繚瀛?----
        % 鏍囬噺姣忔鍐欙紙瑕嗙洊鍐欙紝杩藉姞鍘嗙▼鍚戦噺锛?
        save(char(scalar_file), 'tvec','CL_vec','Cmax_vec','LFrac', ...
            'diff_depth_vec','CL_tip_vec');

        % 瀹屾暣鏂偣姣?CHECKPOINT_INTERVAL 姝ユ垨妫€娴嬪埌璧疯鏃朵繚瀛?
        if mod(tstep, CHECKPOINT_INTERVAL) == 0 || ...
           (crack_initiated && fine_steps_left == DT_FINE_STEPS - 1)
            chk_fn_new = char(fullfile(savefolder, sprintf('chk_%06d.mat', tstep)));
            save(chk_fn_new, 'mesh','physics','solver','dt','tmax','n_max', ...
                'crack_initiated','t_crack','fine_steps_left');
            % 鍒犻櫎鏃ф柇鐐癸紝鍙繚鐣欐渶鏂颁竴涓紙鑺傜渷纾佺洏锛?
            old_chks = dir(fullfile(savefolder, 'chk_*.mat'));
            for kk = 1:length(old_chks)
                if ~strcmp(old_chks(kk).name, sprintf('chk_%06d.mat', tstep))
                    delete(fullfile(savefolder, old_chks(kk).name));
                end
            end
        end

        if plot_realtime && mod(tstep,5)==0
            plot_realtime_fig(physics, tvec, CL_vec, LFrac, diff_depth_vec, params);
        end

        if physics.time >= tmax, break; end
    end

    % 鏈€缁堜繚瀛橈紙end.mat 鏍煎紡涓庡悗澶勭悊鍏煎锛?
    fn_end = char(fullfile(savefolder, 'end.mat'));
    save(fn_end, 'tvec','CL_vec','Cmax_vec','LFrac', ...
        'diff_depth_vec','CL_tip_vec','crack_initiated','t_crack','tmax');
    % 鍚屾椂淇濆瓨 physics 渚涘満鍙橀噺鎻愬彇
    fn_phys = char(fullfile(savefolder, 'end_physics.mat'));
    save(fn_phys, 'mesh','physics','solver');

    fprintf('  [%s] 瀹屾垚锛岃€楁椂 %.1f s\n', params.label, toc(tmr));
end
% =========================================================================
%  鍚庡鐞?
% =========================================================================
function summary = postprocess_all(outroot, figdir, base, sweepA, sweepB)

    blueA   = [0.18 0.49 0.87];
    orangeB = [0.93 0.42 0.14];
    gray0   = [0.4  0.4  0.4 ];
    cmA = parula(length(sweepA.DL_vec) + 2);
    cmB = cool(length(sweepB.u_vec) + 2);

    % --- 璇诲彇缁?A ---
    nA = length(sweepA.DL_vec);
    A.DL  = sweepA.DL_vec;
    A.Lam = zeros(1,nA);
    for i = 1:nA
        sigma_dot = base.young * (sweepA.u_total / base.Ly) / base.tmax;
        tau_sigma = base.sigma_c / sigma_dot;
        % 銆愪慨姝ｃ€戠壒寰侀暱搴︾敤 L_diff锛堣缂濆皷绔埌鍙宠竟鐣岋級锛岃€岄潪璇曟牱楂樺害Ly
        A.Lam(i)  = base.L_diff^2 / (sweepA.DL_vec(i) * tau_sigma);
    end
    A.t_crack    = nan(1,nA); A.LF_end = nan(1,nA);
    A.LF_at_crack= nan(1,nA); A.CLmax  = nan(1,nA);
    A.tvec = cell(1,nA); A.CLv = cell(1,nA); A.LFv = cell(1,nA); A.ddv = cell(1,nA);

    for i = 1:nA
        fn = char(fullfile(outroot, sprintf('GroupA_DL/DL_%s/end.mat', sci2str(sweepA.DL_vec(i)))));
        if exist(fn,'file')
            d = load(fn,'tvec','CL_vec','Cmax_vec','LFrac','t_crack','diff_depth_vec');
            A.t_crack(i) = d.t_crack;
            A.LF_end(i)  = d.LFrac(end);
            A.CLmax(i)   = d.Cmax_vec(end);
            if ~isnan(d.t_crack) && length(d.tvec)>1
                [~,idx] = min(abs(d.tvec - d.t_crack));
                A.LF_at_crack(i) = d.LFrac(idx);
            end
            A.tvec{i} = d.tvec; A.CLv{i} = d.CL_vec;
            A.LFv{i}  = d.LFrac; A.ddv{i} = d.diff_depth_vec;
        else
            fprintf('  [璀﹀憡] 鏈壘鍒扮粍A绠椾緥%d: %s\n', i, fn);
        end
    end

    % --- 璇诲彇缁?B ---
    nB = length(sweepB.u_vec);
    B.u   = sweepB.u_vec;
    B.Lam = zeros(1,nB);
    for i = 1:nB
        sigma_dot = base.young * (sweepB.u_vec(i) / base.Ly) / base.tmax;
        tau_sigma = base.sigma_c / sigma_dot;
        B.Lam(i)  = base.tau_D_ref / tau_sigma;
    end
    B.t_crack    = nan(1,nB); B.LF_end = nan(1,nB);
    B.LF_at_crack= nan(1,nB);
    B.tvec = cell(1,nB); B.CLv = cell(1,nB); B.LFv = cell(1,nB);

    for i = 1:nB
        fn = char(fullfile(outroot, sprintf('GroupB_u/u_%s/end.mat', sci2str(sweepB.u_vec(i)))));
        if exist(fn,'file')
            d = load(fn,'tvec','CL_vec','Cmax_vec','LFrac','t_crack');
            B.t_crack(i) = d.t_crack;
            B.LF_end(i)  = d.LFrac(end);
            if ~isnan(d.t_crack) && length(d.tvec)>1
                [~,idx] = min(abs(d.tvec - d.t_crack));
                B.LF_at_crack(i) = d.LFrac(idx);
            end
            B.tvec{i} = d.tvec; B.CLv{i} = d.CL_vec; B.LFv{i} = d.LFrac;
        else
            fprintf('  [璀﹀憡] 鏈壘鍒扮粍B绠椾緥%d: %s\n', i, fn);
        end
    end

    % --- 璇诲彇鍩哄噯 ---
    ref.t_crack=NaN; ref.LF_end=NaN; ref.tvec=[]; ref.LFv=[];
    fn_ref = char(fullfile(outroot,'GroupC_ref/noH/end.mat'));
    if exist(fn_ref,'file')
        d = load(fn_ref,'tvec','LFrac','t_crack');
        ref.t_crack = d.t_crack; ref.LF_end = d.LFrac(end);
        ref.tvec = d.tvec; ref.LFv = d.LFrac;
    end

    summary.A = A; summary.B = B; summary.ref = ref;

    % =========================================================
    % 鍥?1锛歀ambda vs 璧疯鏃堕棿 & 璧疯鏃跺埢瑁傜紳闀垮害
    % =========================================================
    fig1 = figure('Name','Lambda_competition','Position',[100 100 1100 460]);
    okA = ~isnan(A.t_crack); okB = ~isnan(B.t_crack);

    % --- 宸﹀浘锛氳捣瑁傛椂闂?---
    subplot(1,2,1); hold on; grid on; box on;
    if any(okA)
        plot(A.Lam(okA), A.t_crack(okA)/3600, 'o-', 'Color',blueA, ...
            'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',blueA, ...
            'DisplayName','缁凙锛堟壂鎻廌L锛屽浐瀹歶锛?);
    end
    if any(okB)
        plot(B.Lam(okB), B.t_crack(okB)/3600, 's--', 'Color',orangeB, ...
            'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',orangeB, ...
            'DisplayName','缁凚锛堟壂鎻弖锛屽浐瀹欴L锛?);
    end
    if ~isnan(ref.t_crack)
        yline(ref.t_crack/3600,'--','Color',gray0,'LineWidth',1.5, ...
            'Label',sprintf('鏃犳阿鍩哄噯 u=%.0f渭m', sweepA.u_total*1e6), ...
            'LabelVerticalAlignment','bottom');
    end
    % tmax 涓婇檺绾?
    yline(base.tmax/3600, ':', 'Color',[0.7 0.3 0.3],'LineWidth',1.2, ...
        'Label','t_{max}锛堜豢鐪熶笂闄愶級','LabelVerticalAlignment','top','FontSize',8);
    xline(1,'k:','LineWidth',1.2,'Label','\Lambda=1','LabelVerticalAlignment','top');
    % eps_c 绔栫嚎锛歀ambda瀵瑰簲eps=eps_c锛屽嵆缁凚涓函鍔涘寮€瑁傜殑杈圭晫
    sigma_dot_c = base.sigma_c / (base.tmax);  % tau_sigma = tmax鏃秂ps鎭板ソ=eps_c
    Lam_eps_c = base.tau_D_ref / (base.sigma_c / (base.young * (base.sigma_c/base.young) / base.tmax));
    set(gca,'XScale','log','FontSize',10);
    xlabel('\Lambda = \tau_D / \tau_\sigma','FontSize',12);
    ylabel('璧疯鏃堕棿  [h]','FontSize',12);
    title({'绔炰簤鏁?\Lambda 涓庤捣瑁傛椂闂?, ...
           '缁凙姝ｆ枩鐜囷紙DL鈫戔啋鏃╁紑瑁傦級| 缁凚璐熸枩鐜囷紙u鈫戔啋鏃╁紑瑁傦級'},'FontSize',10);
    legend('Location','best','FontSize',9);
    xl = xlim; yl = ylim;
    text(xl(1)*1.5, yl(2)*0.88, {'鈫?鎵╂暎涓诲','  DL鈫?螞鈫?鏃╁紑瑁?}, ...
        'FontSize',7,'Color',blueA);
    text(xl(2)/2,   yl(2)*0.55, {'鍔犺浇涓诲 鈫?,'u鈫?螞鈫?鏃╁紑瑁?}, ...
        'FontSize',7,'Color',orangeB,'HorizontalAlignment','right');

    % --- 鍙冲浘锛氳捣瑁傛椂鍒昏缂濋暱搴?---
    subplot(1,2,2); hold on; grid on; box on;
    okA2 = ~isnan(A.LF_at_crack); okB2 = ~isnan(B.LF_at_crack);
    if any(okA2)
        plot(A.Lam(okA2), A.LF_at_crack(okA2)*1e3, 'o-', 'Color',blueA, ...
            'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',blueA, ...
            'DisplayName','缁凙锛堣捣瑁傛椂鍒伙級');
    end
    if any(okB2)
        plot(B.Lam(okB2), B.LF_at_crack(okB2)*1e3, 's--', 'Color',orangeB, ...
            'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',orangeB, ...
            'DisplayName','缁凚锛堣捣瑁傛椂鍒伙級');
    end
    if any(okB)
        plot(B.Lam(okB), B.LF_end(okB)*1e3, 's:', 'Color',orangeB, ...
            'LineWidth',1,'MarkerSize',5,'DisplayName','缁凚锛堜豢鐪熺粨鏉熸椂锛?);
    end
    if ~isnan(ref.LF_end)
        yline(ref.LF_end*1e3,'--','Color',gray0,'LineWidth',1.5, ...
            'Label','鏃犳阿鍩哄噯锛坱max锛孏Degrade=0锛?);
    end
    xline(1,'k:','LineWidth',1.2,'Label','\Lambda=1');
    set(gca,'XScale','log','FontSize',10);
    xlabel('\Lambda = \tau_D / \tau_\sigma','FontSize',12);
    ylabel('瑁傜紳闀垮害  L_{frac}  [mm]','FontSize',12);
    title({'绔炰簤鏁?\Lambda 涓庢崯浼ょ▼搴?, ...
           '瀹炵嚎=璧疯鏃跺埢 | 鏃犳阿鍩哄噯鍥犵函鍔涘杈冩參鏁呰缂濇洿闀?},'FontSize',10);
    legend('Location','best','FontSize',9);
    savefig_all(fig1, figdir, 'Fig1_Lambda_competition');

    % =========================================================
    % 鍥?2锛氱粍A鏃堕棿鍘嗙▼锛圕L + LFrac锛屽惈鍏抽敭鏍囨敞锛?
    % =========================================================
    fig2 = figure('Name','GroupA_history','Position',[100 100 1200 500]);

    % --- 宸﹀浘锛欳L 鏃堕棿鍘嗙▼ ---
    subplot(1,2,1); hold on; grid on; box on;
    for i = 1:nA
        if ~isempty(A.tvec{i})
            plot(A.tvec{i}/3600, A.CLv{i}, '-', 'Color',cmA(i+1,:), ...
                'LineWidth',1.5,'DisplayName', ...
                sprintf('DL=%.0e (\\Lambda=%.2f)',A.DL(i),A.Lam(i)));
        end
    end
    % CL0 杈圭晫娴撳害鍙傝€冪嚎锛氭阿鍏呭垎绉疮鏃?CL_avg 瓒嬭繎浜?CL0
    yline(base.CL0, 'r--','LineWidth',1.5, ...
        'Label',sprintf('C_{L0}=%.0f mol/m^3锛堣竟鐣屾祿搴︼級',base.CL0), ...
        'LabelVerticalAlignment','bottom','FontSize',8);
    xlabel('鏃堕棿  [h]','FontSize',11);
    ylabel('\bar{C}_L  [mol/m^3]','FontSize',11);
    title({'缁凙锛氭阿娴撳害婕斿寲锛堜笉鍚孌L锛?, ...
           'DL瓒婂皬CL绉疮瓒婃參锛屽搴旇缂濇墿灞曡秺鏅?},'FontSize',10);
    legend('Location','best','FontSize',7,'NumColumns',2);

    % --- 鍙冲浘锛歀Frac 鏃堕棿鍘嗙▼ ---
    subplot(1,2,2); hold on; grid on; box on;
    for i = 1:nA
        if ~isempty(A.LFv{i})
            plot(A.tvec{i}/3600, A.LFv{i}*1e3, '-', 'Color',cmA(i+1,:), ...
                'LineWidth',1.5,'DisplayName', ...
                sprintf('DL=%.0e (\\Lambda=%.2f)',A.DL(i),A.Lam(i)));
        end
        % 璧疯鏃跺埢鍦嗙偣
        if ~isnan(A.t_crack(i)) && ~isempty(A.LFv{i})
            [~,idx] = min(abs(A.tvec{i} - A.t_crack(i)));
            plot(A.t_crack(i)/3600, A.LFv{i}(idx)*1e3, 'o', ...
                'Color',cmA(i+1,:),'MarkerSize',7,'MarkerFaceColor',cmA(i+1,:), ...
                'HandleVisibility','off');
        end
    end
    % 鏃犳阿鍩哄噯 LFrac 鏃堕棿鍘嗙▼
    if ~isempty(ref.tvec)
        plot(ref.tvec/3600, ref.LFv*1e3, 'k--','LineWidth',1.5, ...
            'DisplayName','鏃犳阿鍩哄噯锛圙Degrade=0锛?);
    end
    yline(0.5,'k:','LineWidth',1,'Label','鍒濆棰勭疆瑁傜紳 0.5mm', ...
        'LabelVerticalAlignment','top','FontSize',8);
    xlabel('鏃堕棿  [h]','FontSize',11);
    ylabel('L_{frac}  [mm]','FontSize',11);
    title({'缁凙锛氳缂濇墿灞曪紙鍦嗙偣=璧疯鏃跺埢锛?, ...
           'DL鈫戔啋鎵╂暎蹇啋鏃╁紑瑁傦紙S鍨嬫洸绾垮乏绉伙級'},'FontSize',10);
    legend('Location','best','FontSize',7,'NumColumns',2);
    savefig_all(fig2, figdir, 'Fig2_GroupA_history');

    % =========================================================
    % 鍥?3锛氱粍B鏃堕棿鍘嗙▼锛圕L + LFrac锛屽惈鍏抽敭鏍囨敞锛?
    % =========================================================
    fig3 = figure('Name','GroupB_history','Position',[100 100 1200 500]);

    % --- 宸﹀浘锛欳L 鏃堕棿鍘嗙▼ ---
    subplot(1,2,1); hold on; grid on; box on;
    for i = 1:nB
        if ~isempty(B.tvec{i})
            plot(B.tvec{i}/3600, B.CLv{i}, '-', 'Color',cmB(i+1,:), ...
                'LineWidth',1.5,'DisplayName', ...
                sprintf('u=%.0e m (\\Lambda=%.3f)',B.u(i),B.Lam(i)));
        end
    end
    yline(base.CL0,'r--','LineWidth',1.5, ...
        'Label',sprintf('C_{L0}=%.0f mol/m^3',base.CL0), ...
        'LabelVerticalAlignment','bottom','FontSize',8);
    xlabel('鏃堕棿  [h]','FontSize',11);
    ylabel('\bar{C}_L  [mol/m^3]','FontSize',11);
    title({'缁凚锛氭阿娴撳害婕斿寲锛堜笉鍚屽姞杞戒綅绉伙級', ...
           '鎵€鏈夌畻渚婥L鐩稿悓锛屽姞杞介€熺巼涓嶅奖鍝嶆阿鎵╂暎'},'FontSize',10);
    legend('Location','best','FontSize',8);

    % --- 鍙冲浘锛歀Frac 鏃堕棿鍘嗙▼ ---
    subplot(1,2,2); hold on; grid on; box on;
    for i = 1:nB
        if ~isempty(B.LFv{i})
            plot(B.tvec{i}/3600, B.LFv{i}*1e3, '-', 'Color',cmB(i+1,:), ...
                'LineWidth',1.5,'DisplayName', ...
                sprintf('u=%.0e m (\\Lambda=%.3f)',B.u(i),B.Lam(i)));
        end
        if ~isnan(B.t_crack(i)) && ~isempty(B.LFv{i})
            [~,idx] = min(abs(B.tvec{i} - B.t_crack(i)));
            plot(B.t_crack(i)/3600, B.LFv{i}(idx)*1e3, 'o', ...
                'Color',cmB(i+1,:),'MarkerSize',7,'MarkerFaceColor',cmB(i+1,:), ...
                'HandleVisibility','off');
        end
    end
    if ~isempty(ref.tvec)
        plot(ref.tvec/3600, ref.LFv*1e3, 'k--','LineWidth',1.5, ...
            'DisplayName','鏃犳阿鍩哄噯锛圙Degrade=0锛?);
    end
    yline(0.5,'k:','LineWidth',1,'Label','鍒濆棰勭疆瑁傜紳', ...
        'LabelVerticalAlignment','top','FontSize',8);
    xlabel('鏃堕棿  [h]','FontSize',11);
    ylabel('L_{frac}  [mm]','FontSize',11);
    title({'缁凚锛氳缂濇墿灞曪紙鍦嗙偣=璧疯鏃跺埢锛?, ...
           'u鈫戔啋螞鈫戔啋鍔犺浇蹇啋姘㈡湭鍏呭垎绉疮鏃跺凡寮€瑁?},'FontSize',10);
    legend('Location','best','FontSize',8);
    savefig_all(fig3, figdir, 'Fig3_GroupB_history');

    % =========================================================
    % 鍥?4锛氭墿鏁ｇ┛閫忔繁搴?vs 瑁傜紳鍓嶆部锛?鏉′唬琛ㄦ€ф洸绾匡級
    %   鏍稿績鏈哄埗锛毼確diff 瓒呰繃 l/2 鍚庢阿杩涘叆鐩稿満鎹熶激鍖猴紝Gc 闄嶄綆锛岃缂濊捣瑁?
    % =========================================================
    nA2 = length(A.DL);
    idx_rep = unique([1, round(nA2/2), nA2]);  % 鎱?涓?蹇?涓夋潯
    cols3 = {blueA; [0 0.65 0.45]; [0.6 0.2 0.8]};
    fig4 = figure('Name','diffusion_front','Position',[100 100 860 520]);
    hold on; grid on; box on;

    yyaxis left;
    for k = 1:length(idx_rep)
        i = idx_rep(k);
        if ~isempty(A.ddv{i})
            plot(A.tvec{i}/3600, A.ddv{i}*1e3, '-', 'Color',cols3{k}, ...
                'LineWidth',2.2,'DisplayName', ...
                sprintf('\\delta_{diff}: DL=%.0e (\\Lambda=%.2f)', A.DL(i), A.Lam(i)));
        end
    end
    % l/2 鍙傝€冪嚎锛毼確diff > l/2 鏃舵阿杩涘叆瑁傜紳鍓嶇鎹熶激鍖猴紝鏄捣瑁傝Е鍙戠殑鍏抽敭闃堝€?
    yline(base.l/2*1e3, '--', 'Color',[0.2 0.2 0.2],'LineWidth',2, ...
        'Label',sprintf('l/2 = %.3f mm  锛堟阿杩涘叆鐩稿満鍖鸿Е鍙戝紑瑁傦級', base.l/2*1e3), ...
        'LabelVerticalAlignment','bottom','FontSize',8);
    ylabel('\delta_{diff} = \surd(D_L \cdot t)  [mm]','FontSize',11,'Color',[0.1 0.1 0.7]);
    ax_l = gca;
    ax_l.YColor = [0.1 0.1 0.7];

    yyaxis right;
    for k = 1:length(idx_rep)
        i = idx_rep(k);
        if ~isempty(A.LFv{i})
            plot(A.tvec{i}/3600, A.LFv{i}*1e3, '--', 'Color',cols3{k}, ...
                'LineWidth',1.8,'DisplayName', ...
                sprintf('L_{frac}: DL=%.0e', A.DL(i)));
        end
        % 鍦ㄨ捣瑁傛椂鍒荤敾绔栫嚎锛屽搴旀墿鏁ｆ繁搴﹀垰瓒呰繃l/2鐨勬椂鍒?
        if ~isnan(A.t_crack(i))
            xline(A.t_crack(i)/3600, ':', 'Color',cols3{k},'LineWidth',1.2, ...
                'HandleVisibility','off');
        end
    end
    % 鍒濆棰勭疆瑁傜紳鍙傝€冪嚎
    yline(0.5,':','LineWidth',1,'Color',[0.6 0.6 0.6], ...
        'Label','鍒濆棰勭疆瑁傜紳 0.5mm','LabelVerticalAlignment','top','FontSize',8);
    ylabel('L_{frac}  [mm]','FontSize',11,'Color',[0.7 0.3 0.1]);
    ax_r = gca;
    ax_r.YColor = [0.7 0.3 0.1];
    xlabel('鏃堕棿  [h]','FontSize',11);
    title({'鎵╂暎绌块€忔繁搴︼紙瀹炵嚎锛塿s 瑁傜紳鍓嶆部锛堣櫄绾匡級', ...
           '绔栫嚎=璧疯鏃跺埢 | \delta_{diff} 瓒呰繃 l/2 鍚庤缂濋殢涔嬫墿灞?},'FontSize',11);
    legend('Location','best','FontSize',8,'NumColumns',2);
    savefig_all(fig4, figdir, 'Fig4_diffusion_front');

    fprintf('\n鍥剧墖宸蹭繚瀛樿嚦 %s\n', figdir);
end


% =========================================================================
%  瀹炴椂缁樺浘
% =========================================================================
function plot_realtime_fig(physics, tvec, CL_vec, LFrac, diff_depth_vec, params)
    figure(9999); clf;
    subplot(2,3,1);
        physics.PlotNodal("phi",0,"Internal");
        title('\phi锛堟崯浼わ級'); colorbar; caxis([0 1]);
    subplot(2,3,2);
        physics.PlotIP("sh","Internal");
        title('\sigma_H锛堥潤姘村簲鍔涳級'); colorbar;
    subplot(2,3,3);
        physics.PlotNodal("CL",0,"Internal");
        title('C_L锛堟櫠鏍兼阿锛?); colorbar;
    subplot(2,3,4);
        plot(tvec/3600, CL_vec,'b-','LineWidth',1.5);
        xlabel('t [h]'); ylabel('\bar{C}_L'); title('骞冲潎姘㈡祿搴?); grid on;
    subplot(2,3,5);
        plot(tvec/3600, LFrac*1e3,'r-','LineWidth',1.5);
        xlabel('t [h]'); ylabel('L_{frac} [mm]'); title('瑁傜紳闀垮害'); grid on;
    subplot(2,3,6);
        yyaxis left
        plot(tvec/3600, diff_depth_vec*1e3,'b-','LineWidth',1.8); hold on;
        yline(params.l/2*1e3,'b--','l/2');
        ylabel('\delta_{diff} [mm]');
        yyaxis right
        plot(tvec/3600, LFrac*1e3,'r-','LineWidth',1.5);
        ylabel('L_{frac} [mm]');
        xlabel('t [h]'); title('鎵╂暎鍓嶆部 vs 瑁傜紳'); grid on;
    sgtitle(sprintf('DL=%.1e  u=%.1em  t=%.2fh', ...
        params.DL, params.u_total, tvec(end)/3600));
    drawnow;
end


% =========================================================================
%  杈呭姪鍑芥暟
% =========================================================================
function s = sci2str(v)
    s = strrep(sprintf('%.2e',v),'+','');
    s = strrep(s,'.00','');
end

function savefig_all(fig, figdir, basename)
    set(fig,'PaperPositionMode','auto');
    savefig(fig, char(fullfile(figdir,[basename,'.fig'])));
    print(fig, char(fullfile(figdir,[basename,'.png'])),'-dpng','-r300');
    print(fig, char(fullfile(figdir,[basename,'.eps'])),'-depsc','-r300');
end