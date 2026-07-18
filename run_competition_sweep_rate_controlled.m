function run_competition_sweep_rate_controlled(run_sims, case_filter)
if nargin < 1, run_sims = true; end
if nargin < 2, case_filter = ''; end
%RUN_COMPETITION_SWEEP_RATE_CONTROLLED Revised IJHE competition sweep.
%   Lambda = tau_D / tau_sigma, with tau_D = L^2 / DL and L = 2 mm from
%   the charged left boundary to the initial crack tip.
%
%   Group A: fixed u_total = 0.022 mm and tmax = 10 h; vary DL.
%   Group B: fixed DL = 1e-9 m^2/s and u_total = 0.022 mm; vary tmax.
%   Group B no-H: rate-specific no-hydrogen baselines for every tmax.
%
%   Outputs:
%     ./Results_Sweep/GroupA_DL/
%     ./Results_Sweep/GroupB_rate/
%     ./Results_Sweep/GroupB_noH_rate/
%     ./Results_Sweep/summary.mat
%     ./Results_Sweep/figures/

% =========================================================================
% Run configuration
% =========================================================================
RUN_SIMS      = run_sims;
RUN_GROUP_A   = true;
RUN_GROUP_B   = true;
RUN_GROUP_C   = false;  % Group B creates rate-specific no-H baselines.
PLOT_REALTIME = false;

%--- 寮哄埗閲嶆柊璁＄畻寮€鍏?---
FORCE_RERUN_A = false;
FORCE_RERUN_B = false;
FORCE_RERUN_C = false;

%--- 缃戞牸鍙傛暟 ---
base.Lx       = 5e-3;     % 璇曟牱瀹藉害 [m]

base.Ly       = 50e-3;    % Specimen height [m]
base.a0_frac  = 0.4;      % Initial crack length as a fraction of Lx.
base.Nx       = 25;
base.Ny       = 250;
base.l        = 0.25e-3;  % 鐩稿満闀垮害灏哄害 [m]
base.ipcount1D = 4;

%--- 鐗╃悊鍙傛暟 ---
base.young    = 200e9;
base.poisson  = 0.3;
base.kmin     = 1e-10;
% Gc = 50 J/m^2锛孉T2鍏紡: sigma_c = sqrt(27*E*Gc/(256*l)) = 65 MPa (AT2; the 3/8 form is AT1)锛宔ps_c = 6.12e-4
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

%--- Sweep definitions ---
% Group A fixes u_total = 0.022 mm and varies DL. Lambda uses L = 2 mm,
% the distance from the left hydrogen boundary to the initial crack tip.
sweepA.DL_vec  = logspace(-11, -8, 9);
sweepA.u_total = 0.022e-3;   % [m]

% Group B fixes the final displacement and diffusivity, then varies loading
% duration. This isolates loading-rate effects from displacement-amplitude
% and stored-energy changes. Each H case is paired with a rate-specific no-H
% baseline under the same tmax.
sweepB.u_total    = 0.022e-3;                 % [m], fixed final displacement for rate study
sweepB.tmax_hours = [0.5, 1, 2, 5, 10, 20];   % [h]
sweepB.tmax_vec   = sweepB.tmax_hours * 3600; % [s]
sweepB.DL         = 1e-9;


% =========================================================================
%  鈶?鍒濆鍖?
% =========================================================================
addpath(genpath('./Models'))
addpath(genpath('./Shapes'))

outroot = './Results_Sweep_a0_2mm';   % corrected geometry: true 2 mm edge pre-crack
figdir  = char(fullfile(outroot, 'figures'));
mkdir(outroot);
mkdir(figdir);

% 璁＄畻涓寸晫搴斿彉鍜岀壒寰佹椂闂?
% sigma_c 鐢?base.Gc 鐩存帴璁＄畻锛圓T2鍏紡锛?
base.sigma_c = sqrt(base.young * base.Gc * 27 / (256 * base.l));  % AT2 homogeneous peak stress (Tanne et al. 2018): sqrt(27 E Gc /256 l) = 65.0 MPa

% Diffusion length for initiation: hydrogen source boundary to initial crack tip.
base.L_diff   = base.Lx * base.a0_frac;  % = 2 mm, hydrogen source to initial crack tip.
base.tau_D_ref = base.L_diff^2 / base.DL_ref;

fprintf('\n=== 绔炰簤鏈哄埗鎵弿锛堝畬鏁寸増锛孲SRT宸ュ喌锛?==\n');
fprintf('璇曟牱: %.0fx%.0f mm | l=%.3f mm | tmax=%.0f h\n', ...
    base.Lx*1000, base.Ly*1000, base.l*1000, base.tmax/3600);
fprintf('鐗瑰緛鎵╂暎闀垮害 L=%.1fmm (left boundary to initial crack tip)\n', base.L_diff*1e3);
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
    dirsB = {'GroupB_rate','GroupB_noH_rate'};
    for kk = 1:numel(dirsB)
        d = char(fullfile(outroot, dirsB{kk}));
        if exist(d,'dir'), rmdir(d,'s'); fprintf('[cache] removed %s\n', d); end
    end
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
        for i = 1:length(sweepB.tmax_vec)
            tmax_i = sweepB.tmax_vec(i);
            tag = rate_tag(tmax_i/3600);
            sigma_dot = base.young * (sweepB.u_total / base.Ly) / tmax_i;
            tau_sigma = base.sigma_c / sigma_dot;
            Lam = base.tau_D_ref / tau_sigma;

            p = base;
            p.tmax      = tmax_i;
            p.DL        = sweepB.DL;
            p.u_total   = sweepB.u_total;
            p.GDegrade  = base.GDegrade;
            p.stop_after_crack = true;
            p.savefolder = fullfile(outroot, sprintf('GroupB_rate/tmax_%s_h', tag));
            p.label     = sprintf('B-%d tmax=%.3gh Lambda=%.3f H', i, tmax_i/3600, Lam);
            all_cases{end+1} = p;

            p0 = p;
            p0.GDegrade  = 0;
            p0.CL0       = 0;
            p0.DL        = 0;
            p0.stop_after_crack = true;
            p0.savefolder = fullfile(outroot, sprintf('GroupB_noH_rate/tmax_%s_h', tag));
            p0.label     = sprintf('B0-%d tmax=%.3gh noH', i, tmax_i/3600);
            all_cases{end+1} = p0;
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

    if ~isempty(case_filter)
        keep = cellfun(@(p) contains(p.label, case_filter), all_cases);
        all_cases = all_cases(keep);
        fprintf('[filter] "%s" -> %d case(s)\n', case_filter, numel(all_cases));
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
    N_WORKERS = 4;   % Process-parallel across cases; per-step checkpoints make crashes recoverable.

    if N_WORKERS > 1
        delete(gcp('nocreate'));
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
        for c = 1:n_cases
            params_c = all_cases{c};
            fprintf('\n>>> 杩愯绠椾緥: %s\n', params_c.label);
            run_single_sim_fast(params_c, false, false);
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

    if nargin < 3, use_inner_par = false; end
    if ~isfield(params, 'stop_after_crack'), params.stop_after_crack = false; end
    no_hydrogen_model = (params.GDegrade == 0) && (params.CL0 == 0) && (params.DL == 0);

    CHECKPOINT_INTERVAL = 1;    % Save every step to recover from intermittent MATLAB access violations.
    DT_GROWTH           = 1.05; % 姝ｅ父闃舵鏃堕棿姝ュ闀跨巼
    DT_GROWTH_FINE      = 1.02; % 瑁傜紳鎵╁睍闃舵锛堟參澧為暱锛?
    DT_FINE_STEPS       = 30;   % 妫€娴嬪埌璧疯鍚庝繚鎸佺粏姝ョ殑姝ユ暟
    MAX_DT_FACTOR       = 100;  % 鏈€澶ф椂闂存 = dt_base * MAX_DT_FACTOR
    FINE_DT_FACTOR      = 5;    % Post-initiation fine-step cap.

    savefolder = char(params.savefolder);
    mkdir(savefolder);
    sf = [savefolder, '/'];

    end_file = fullfile(savefolder, 'end.mat');
    if exist(end_file, 'file')
        fprintf('  [skip] completed case exists: %s\n', end_file);
        return;
    end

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
        if isempty(getCurrentTask())
            delete(gcp('nocreate'));
        end
        parpool('threads');
    else
        if isempty(getCurrentTask())
            delete(gcp('nocreate'));
            % Serial run: let the sparse direct solver use several threads
            % (implicit multithreading only; no thread pool is created).
            maxNumCompThreads(8);
        else
            % Inside a process worker: limit implicit threads so that
            % N_WORKERS x threads stays below the physical core count.
            maxNumCompThreads(5);
        end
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
        no_hydrogen_model = (params.GDegrade == 0) && (params.CL0 == 0) && (params.DL == 0);
        if no_hydrogen_model
            di.dofs = {"dx", "dy", "phi"};
            di.Step = [2,    2,    1  ];
        else
            di.dofs = {"dx", "dy", "phi", "CL"};
            di.Step = [2,    2,    1,     3  ];
        end

        % 鏂鑳斤細鐩存帴浣跨敤 params.Gc锛堝凡鍦ㄩ厤缃尯鎸囧畾鍚堢悊鍊硷級
        % 涓嶅啀浣跨敤鍘熷鐨勮嚜鍔ㄨ绠楀叕寮忥紙璇ュ叕寮忕粰鍑?Gc=1e7 J/m2锛岀墿鐞嗕笂涓嶅悎鐞嗭級
        Gc = params.Gc;
        physics_in = {};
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
        physics_in{1}.a0       = params.a0_frac * params.Lx;  % 2 mm edge pre-crack

        next_model = 2;
        if ~no_hydrogen_model
            physics_in{next_model}.type   = "HydrogenDiffusion";
            physics_in{next_model}.Egroup = "Internal";
            physics_in{next_model}.DL     = params.DL;
            physics_in{next_model}.NL     = params.NL;
            physics_in{next_model}.gb     = params.gb;
            physics_in{next_model}.NT     = params.NT;
            physics_in{next_model}.kmin   = params.kmin;
            next_model = next_model + 1;
        end

        physics_in{next_model}.type   = "Constrainer";
        physics_in{next_model}.Ngroup = "Bottom";
        physics_in{next_model}.dofs   = {"dy"};
        physics_in{next_model}.conVal = [0];
        next_model = next_model + 1;

        physics_in{next_model}.type   = "Constrainer";
        physics_in{next_model}.Ngroup = "LeftBottom";
        physics_in{next_model}.dofs   = {"dx"};
        physics_in{next_model}.conVal = [0];
        next_model = next_model + 1;

        physics_in{next_model}.type   = "Constrainer";
        physics_in{next_model}.Ngroup = "Top";
        physics_in{next_model}.dofs   = {"dy"};
        physics_in{next_model}.conVal = [0];
        next_model = next_model + 1;

        physics_in{next_model}.type   = "Constrainer";
        physics_in{next_model}.Ngroup = "LeftTop";
        physics_in{next_model}.dofs   = {"dx"};
        physics_in{next_model}.conVal = [0];
        next_model = next_model + 1;

        if ~no_hydrogen_model
            physics_in{next_model}.type   = "Constrainer";
            physics_in{next_model}.Ngroup = "Left";
            physics_in{next_model}.dofs   = {"CL"};
            physics_in{next_model}.conVal = [params.CL0];
        end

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

        keep_n = min(length(tvec), restart_num + 1);
        tvec           = tvec(1:keep_n);
        CL_vec         = CL_vec(1:keep_n);
        Cmax_vec       = Cmax_vec(1:keep_n);
        LFrac          = LFrac(1:keep_n);
        diff_depth_vec = diff_depth_vec(1:keep_n);
        CL_tip_vec     = CL_tip_vec(1:keep_n);
        startstep = restart_num + 1;
    end

    top_model_idx = [];
    for model_i = 1:length(physics.models)
        if isprop(physics.models{model_i}, 'myGroup') && strcmp(char(physics.models{model_i}.myGroup), 'Top')
            top_model_idx = model_i;
            break;
        end
    end
    if isempty(top_model_idx)
        error('Top displacement constrainer not found.');
    end

    % ---- Crack-tip probe: node closest to the initial crack tip ----
    % The initial edge crack runs along y = Ly/2 from x = 0 to x = a0.
    a0_len = params.a0_frac * params.Lx;
    y_mid  = max(mesh.Nodes(:,2)) / 2;
    [~, tip_node] = min((mesh.Nodes(:,1) - a0_len).^2 + (mesh.Nodes(:,2) - y_mid).^2);
    fprintf('  [tip probe] node %d at (%.3f, %.3f) mm\n', tip_node, ...
        mesh.Nodes(tip_node,1)*1e3, mesh.Nodes(tip_node,2)*1e3);
    if ~no_hydrogen_model
        [tipDofType, tipDofStep] = physics.dofSpace.getDofType({"CL"});
        tip_CL_dof  = physics.dofSpace.getDofIndices(tipDofType(1), tip_node);
        tip_CL_step = tipDofStep(1);
    end

    dt_max = params.dt_base * MAX_DT_FACTOR;
    dt_fine_max = params.dt_base * FINE_DT_FACTOR;
    tmr = tic;

    for tstep = startstep:n_max

        if params.stop_after_crack && crack_initiated && no_hydrogen_model
            fprintf('  [early-stop] no-H crack initiation resolved; writing end state.\n');
            break;
        end

        % ---- 鑷€傚簲鏃堕棿姝?----
        just_cracked = false;
        if fine_steps_left > 0
            growth = DT_GROWTH_FINE;
            dt_cap = dt_fine_max;
            fine_steps_left = fine_steps_left - 1;
        else
            growth = DT_GROWTH;
            dt_cap = dt_max;
        end
        physics.dt = min(dt * growth, dt_cap);
        if tstep == startstep, physics.dt = min(dt, dt_cap); end  % 鏂偣閲嶅惎鏃剁敤淇濆瓨鐨刣t

        % 鏂滃潯鍔犺浇
        u_ramp = params.u_total * min(1.0, physics.time / params.tmax);
        physics.models{top_model_idx}.conVal = [u_ramp];

        solver.Solve();
        physics.time = physics.time + physics.dt;
        dt = physics.dt;

        % ---- 璁板綍鏍囬噺锛堣交閲忥紝姣忔锛?----
        tvec(end+1)     = tvec(end) + physics.dt;
        if no_hydrogen_model
            CL_vec(end+1)   = 0;
            Cmax_vec(end+1) = 0;
        else
            CL_vec(end+1)   = physics.models{2}.CL_int ./ mesh.Area(1);
            Cmax_vec(end+1) = physics.models{2}.CL_max;
        end
        if isempty(physics.models{1}.LFrac)
            LFrac(end+1) = 0;
        else
            LFrac(end+1) = physics.models{1}.LFrac;
        end
        diff_depth_vec(end+1) = sqrt(params.DL * physics.time);
        if no_hydrogen_model
            CL_tip_vec(end+1) = 0;
        else
            % Lattice hydrogen concentration at the initial crack-tip node
            % (NOT the domain maximum, which sits next to the charged boundary).
            CL_tip_vec(end+1) = physics.StateVec{tip_CL_step}(tip_CL_dof);
        end

        fprintf('  Step %d | t=%.2fs | dt=%.2fs | LFrac=%.4fmm\n', ...
            tstep, physics.time, physics.dt, LFrac(end)*1e3);

        % ---- 璧疯妫€娴?+ 鑷€傚簲缁嗘 ----
        if ~crack_initiated && length(LFrac) > 2
            crack_threshold = LFrac(2) + params.l;
            if LFrac(end) > crack_threshold
                crack_initiated = true;
                t_prev = tvec(end-1);
                t_curr = tvec(end);
                lf_prev = LFrac(end-1);
                lf_curr = LFrac(end);
                if lf_curr > lf_prev
                    alpha = max(0, min(1, (crack_threshold - lf_prev) / (lf_curr - lf_prev)));
                    t_crack = t_prev + alpha * (t_curr - t_prev);
                else
                    t_crack = physics.time;
                end
                fine_steps_left = DT_FINE_STEPS;  % 鍒囨崲鍒扮粏姝ユ崟鎹夋墿灞曡繃绋?
                dt = params.dt_base;
                just_cracked = true;
                fprintf('  *** Initiation! t_crack=%.2fs (%.4fh) -> switch to fine steps ***\n', ...
                    t_crack, t_crack/3600);
                % Persist the full field state at initiation for contour plots
                % and local-metric extraction (never deleted, unlike chk_*).
                fn_ac = char(fullfile(savefolder, 'at_crack_physics.mat'));
                save(fn_ac, 'mesh','physics','t_crack');
            end
        end

        % ---- 绋€鐤忔柇鐐逛繚瀛?----
        % 鏍囬噺姣忔鍐欙紙瑕嗙洊鍐欙紝杩藉姞鍘嗙▼鍚戦噺锛?
        save(char(scalar_file), 'tvec','CL_vec','Cmax_vec','LFrac', ...
            'diff_depth_vec','CL_tip_vec');

        % 瀹屾暣鏂偣姣?CHECKPOINT_INTERVAL 姝ユ垨妫€娴嬪埌璧疯鏃朵繚瀛?
        if mod(tstep, CHECKPOINT_INTERVAL) == 0 || just_cracked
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

        if params.stop_after_crack && crack_initiated && fine_steps_left <= 0
            fprintf('  [early-stop] crack initiation resolved; stopping after post-initiation fine steps.\n');
            break;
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

    if ~exist(figdir,'dir'), mkdir(figdir); end

    blueA   = [0.18 0.49 0.87];
    orangeB = [0.93 0.42 0.14];
    gray0   = [0.35 0.35 0.35];
    cmA = parula(numel(sweepA.DL_vec) + 2);
    cmB = cool(numel(sweepB.tmax_vec) + 2);

    % Group A: fixed loading path, varied diffusivity.
    nA = numel(sweepA.DL_vec);
    A = init_series(nA);
    A.DL = sweepA.DL_vec;
    A.u_total = sweepA.u_total;
    A.tmax = repmat(base.tmax, 1, nA);
    A.Lam = nan(1,nA);
    for i = 1:nA
        sigma_dot = base.young * (sweepA.u_total / base.Ly) / base.tmax;
        tau_sigma = base.sigma_c / sigma_dot;
        A.Lam(i)  = base.L_diff^2 / (sweepA.DL_vec(i) * tau_sigma);
        fn = char(fullfile(outroot, sprintf('GroupA_DL/DL_%s/end.mat', sci2str(sweepA.DL_vec(i)))));
        d = read_case(fn);
        if d.exists
            A = fill_series(A, i, d);
        else
            fprintf('  [warn] missing Group A case %d: %s\n', i, fn);
        end
    end

    % Group B: fixed final displacement, varied loading duration.
    nB = numel(sweepB.tmax_vec);
    B = init_series(nB);
    B0 = init_series(nB);
    B.u_total = repmat(sweepB.u_total, 1, nB);
    B0.u_total = B.u_total;
    B.tmax = sweepB.tmax_vec;
    B0.tmax = sweepB.tmax_vec;
    B.tmax_hours = sweepB.tmax_vec / 3600;
    B0.tmax_hours = B.tmax_hours;
    B.DL = repmat(sweepB.DL, 1, nB);
    B0.DL = B.DL;
    B.Lam = nan(1,nB);
    B0.Lam = nan(1,nB);

    for i = 1:nB
        tmax_i = sweepB.tmax_vec(i);
        sigma_dot = base.young * (sweepB.u_total / base.Ly) / tmax_i;
        tau_sigma = base.sigma_c / sigma_dot;
        B.Lam(i) = base.tau_D_ref / tau_sigma;
        B0.Lam(i) = B.Lam(i);
        tag = rate_tag(tmax_i/3600);

        fnH = char(fullfile(outroot, sprintf('GroupB_rate/tmax_%s_h/end.mat', tag)));
        dH = read_case(fnH);
        if dH.exists
            B = fill_series(B, i, dH);
        else
            fprintf('  [warn] missing Group B H case %d: %s\n', i, fnH);
        end

        fn0 = char(fullfile(outroot, sprintf('GroupB_noH_rate/tmax_%s_h/end.mat', tag)));
        d0 = read_case(fn0);
        if d0.exists
            B0 = fill_series(B0, i, d0);
        else
            fprintf('  [warn] missing Group B no-H case %d: %s\n', i, fn0);
        end
    end

    denom = B0.t_crack;
    denom(~isfinite(denom) | denom <= 0) = NaN;
    B.t_norm = B.t_crack ./ denom;
    B.susceptibility = 1 - B.t_norm;

    % Group A has one rate-matched no-H reference because the loading path is fixed.
    A.t_norm = nan(size(A.t_crack));
    A.susceptibility = nan(size(A.t_crack));

    % Backward-compatible reference: prefer explicit Group C; otherwise use
    % the rate-specific no-H case at the nominal 10 h loading duration.
    ref = struct('t_crack',NaN,'LF_end',NaN,'tvec',[],'LFv',[]);
    fn_ref = char(fullfile(outroot,'GroupC_ref/noH/end.mat'));
    dref = read_case(fn_ref);
    if dref.exists
        ref.t_crack = dref.t_crack;
        ref.LF_end = dref.LF_end;
        ref.tvec = dref.tvec;
        ref.LFv = dref.LFv;
    elseif nB > 0
        [~,idx_ref] = min(abs(B0.tmax - base.tmax));
        ref.t_crack = B0.t_crack(idx_ref);
        ref.LF_end = B0.LF_end(idx_ref);
        ref.tvec = B0.tvec{idx_ref};
        ref.LFv = B0.LFv{idx_ref};
    end

    if isfinite(ref.t_crack) && ref.t_crack > 0
        A.t_norm = A.t_crack ./ ref.t_crack;
        A.susceptibility = 1 - A.t_norm;
    end

    summary.A = A;
    summary.B = B;
    summary.B0 = B0;
    summary.ref = ref;

    make_rate_controlled_figures(figdir, base, A, B, B0, blueA, orangeB, gray0, cmA, cmB);
    fprintf('\nRate-controlled figures saved to %s\n', figdir);

    function S = init_series(n)
        S.t_crack = nan(1,n);
        S.LF_end = nan(1,n);
        S.LF_at_crack = nan(1,n);
        S.CLavg_end = nan(1,n);
        S.Cmax_end = nan(1,n);
        S.CLtip_at_crack = nan(1,n);
        S.Cmax_at_crack = nan(1,n);
        S.tvec = cell(1,n);
        S.CLv = cell(1,n);
        S.Cmaxv = cell(1,n);
        S.CLtipv = cell(1,n);
        S.LFv = cell(1,n);
        S.ddv = cell(1,n);
    end

    function S = fill_series(S, i, d)
        S.t_crack(i) = d.t_crack;
        S.LF_end(i) = d.LF_end;
        S.LF_at_crack(i) = d.LF_at_crack;
        S.CLavg_end(i) = d.CLavg_end;
        S.Cmax_end(i) = d.Cmax_end;
        S.CLtip_at_crack(i) = d.CLtip_at_crack;
        S.Cmax_at_crack(i) = d.Cmax_at_crack;
        S.tvec{i} = d.tvec;
        S.CLv{i} = d.CLv;
        S.Cmaxv{i} = d.Cmaxv;
        S.CLtipv{i} = d.CLtipv;
        S.LFv{i} = d.LFv;
        S.ddv{i} = d.ddv;
    end

    function d = read_case(fn)
        d.exists = exist(fn,'file') == 2;
        d.tvec = [];
        d.CLv = [];
        d.Cmaxv = [];
        d.CLtipv = [];
        d.LFv = [];
        d.ddv = [];
        d.t_crack = NaN;
        d.LF_end = NaN;
        d.LF_at_crack = NaN;
        d.CLavg_end = NaN;
        d.Cmax_end = NaN;
        d.CLtip_at_crack = NaN;
        d.Cmax_at_crack = NaN;
        if ~d.exists, return; end

        raw = load(fn);
        if isfield(raw,'tvec'), d.tvec = raw.tvec; end
        if isfield(raw,'CL_vec'), d.CLv = raw.CL_vec; end
        if isfield(raw,'Cmax_vec'), d.Cmaxv = raw.Cmax_vec; end
        if isfield(raw,'CL_tip_vec'), d.CLtipv = raw.CL_tip_vec; end
        if isfield(raw,'LFrac'), d.LFv = raw.LFrac; end
        if isfield(raw,'diff_depth_vec'), d.ddv = raw.diff_depth_vec; end
        if isfield(raw,'t_crack'), d.t_crack = raw.t_crack; end

        d.LF_end = last_or_nan(d.LFv);
        d.CLavg_end = last_or_nan(d.CLv);
        d.Cmax_end = last_or_nan(d.Cmaxv);

        if ~isnan(d.t_crack) && ~isempty(d.tvec)
            [~,idx] = min(abs(d.tvec - d.t_crack));
            d.LF_at_crack = value_at(d.LFv, idx);
            d.CLtip_at_crack = value_at(d.CLtipv, idx);
            d.Cmax_at_crack = value_at(d.Cmaxv, idx);
        end
    end

    function v = last_or_nan(x)
        if isempty(x)
            v = NaN;
        else
            v = x(end);
        end
    end

    function v = value_at(x, idx)
        if isempty(x) || idx > numel(x)
            v = NaN;
        else
            v = x(idx);
        end
    end
end

function make_rate_controlled_figures(figdir, base, A, B, B0, blueA, orangeB, gray0, cmA, cmB)

    okA = isfinite(A.t_crack);
    okB = isfinite(B.t_crack);
    okB0 = isfinite(B0.t_crack);
    okAn = isfinite(A.t_norm);
    okBn = isfinite(B.t_norm);

    if any(okA) || any(okB)
        fig0 = figure('Name','CompetitionMap_Revised','Color','w','Visible','off', ...
            'Position',[100 100 1120 460]);

        subplot(1,2,1); hold on; grid on; box on;
        if any(okA)
            plot(A.Lam(okA), A.t_crack(okA)/3600, 'o-', 'Color', blueA, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',blueA, ...
                'DisplayName','Group A: D_L sweep');
        end
        if any(okB)
            plot(B.Lam(okB), B.t_crack(okB)/3600, 's-', 'Color', orangeB, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',orangeB, ...
                'DisplayName','Group B: rate sweep, H');
        end
        if any(okB0)
            plot(B0.Lam(okB0), B0.t_crack(okB0)/3600, 'd--', 'Color', gray0, ...
                'LineWidth',1.5,'MarkerSize',6,'MarkerFaceColor','w', ...
                'DisplayName','Group B: rate-matched no-H');
        end
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('Crack initiation time [h]');
        title(sprintf('Competition map with L = %.1f mm', base.L_diff*1e3));
        legend('Location','best');

        subplot(1,2,2); hold on; grid on; box on;
        if any(okA)
            plot(A.Lam(okA), A.CLtip_at_crack(okA), 'o-', 'Color', blueA, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',blueA, ...
                'DisplayName','Group A');
        end
        if any(okB)
            plot(B.Lam(okB), B.CLtip_at_crack(okB), 's-', 'Color', orangeB, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',orangeB, ...
                'DisplayName','Group B H');
        end
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('C_L^{tip} at initiation [mol m^{-3}]');
        title('Local hydrogen at initiation');
        legend('Location','best');

        savefig_all(fig0, figdir, 'Fig_competition_map_revised');
        close(fig0);
    end

    if any(okAn) || any(okBn)
        fig1 = figure('Name','SusceptibilityMap_Revised','Color','w','Visible','off', ...
            'Position',[100 100 1120 460]);
        subplot(1,2,1); hold on; grid on; box on;
        if any(okAn)
            plot(A.Lam(okAn), A.t_norm(okAn), 'o-', 'Color', blueA, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',blueA, ...
                'DisplayName','Group A / no-H at 10 h');
        end
        if any(okBn)
            plot(B.Lam(okBn), B.t_norm(okBn), 's-', 'Color', orangeB, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',orangeB, ...
                'DisplayName','Group B / rate-matched no-H');
        end
        yline(1,'--','Color',gray0,'LineWidth',1.2,'DisplayName','no-H baseline');
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('t_{crack,H} / t_{crack,noH}');
        title('Rate-specific normalization');
        legend('Location','best');

        subplot(1,2,2); hold on; grid on; box on;
        if any(okAn)
            plot(A.Lam(okAn), 100*A.susceptibility(okAn), 'o-', 'Color', blueA, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',blueA, ...
                'DisplayName','Group A');
        end
        if any(okBn)
            plot(B.Lam(okBn), 100*B.susceptibility(okBn), 's-', 'Color', orangeB, ...
                'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',orangeB, ...
                'DisplayName','Group B');
        end
        yline(0,'--','Color',gray0,'LineWidth',1.2,'DisplayName','no-H baseline');
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('Hydrogen susceptibility, 1 - t_H/t_{noH} [%]');
        title('Susceptibility index');
        legend('Location','best');

        savefig_all(fig1, figdir, 'Fig_susceptibility_map_revised');
        savefig_all(fig1, figdir, 'Fig_rate_controlled_normalized');
        close(fig1);
    end

    if any(okBn)
        fig1b = figure('Name','EngineeringTrendMap_Revised','Color','w','Visible','off', ...
            'Position',[100 100 780 560]);
        hold on; grid on; box on;
        yband = [0 100];
        patch([1e-3 0.1 0.1 1e-3], [yband(1) yband(1) yband(2) yband(2)], ...
            [0.80 0.90 1.00], 'EdgeColor','none','FaceAlpha',0.22, ...
            'HandleVisibility','off');
        patch([0.1 3 3 0.1], [yband(1) yband(1) yband(2) yband(2)], ...
            [1.00 0.90 0.78], 'EdgeColor','none','FaceAlpha',0.22, ...
            'HandleVisibility','off');
        patch([3 30 30 3], [yband(1) yband(1) yband(2) yband(2)], ...
            [1.00 0.84 0.84], 'EdgeColor','none','FaceAlpha',0.22, ...
            'HandleVisibility','off');

        if any(okAn)
            plot(A.Lam(okAn), 100*A.susceptibility(okAn), 'o--', ...
                'Color', blueA, 'LineWidth',1.7,'MarkerSize',6, ...
                'MarkerFaceColor','w','DisplayName','Group A / 10 h no-H');
        end
        plot(B.Lam(okBn), 100*B.susceptibility(okBn), 's-', ...
            'Color', orangeB, 'LineWidth',2.2,'MarkerSize',7, ...
            'MarkerFaceColor',orangeB,'DisplayName','Group B / rate-matched no-H');
        yline(0,'--','Color',gray0,'LineWidth',1.1,'HandleVisibility','off');
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlim([1e-3 30]);
        ylim(yband);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('Hydrogen susceptibility, 1 - t_H/t_{noH} [%]');
        title('Trend-level SSRT interpretation');
        text(0.002, 92, 'diffusion-limited', 'Color', blueA, 'FontAngle','italic');
        text(0.18, 92, 'competition-controlled', 'Color', orangeB, 'FontAngle','italic');
        text(4.2, 92, 'loading-dominated', 'Color', [0.75 0.15 0.12], 'FontAngle','italic');
        text(0.006, 16, 'slower loading allows greater local H exposure', ...
            'Color', [0.20 0.20 0.20], 'FontSize',9);
        legend('Location','best');
        savefig_all(fig1b, figdir, 'Fig_engineering_trend_map_revised');
        close(fig1b);
    end

    if any(cellfun(@(x) ~isempty(x), B.CLtipv))
        fig2 = figure('Name','RateControlled_CLtip','Color','w','Visible','off', ...
            'Position',[100 100 1120 460]);
        % Physical-time axes: at fixed DL the transport problem is nearly
        % loading-rate independent, so the histories should be compared at
        % the same physical time (NOT at the same t/tmax). Crack markers
        % show where each loading rate terminates its exposure window.
        subplot(1,2,1); hold on; grid on; box on;
        for i = 1:numel(B.tmax)
            if ~isempty(B.CLtipv{i}) && ~isempty(B.tvec{i})
                plot(B.tvec{i}/3600, B.CLtipv{i}, '-', 'Color', cmB(i+1,:), ...
                    'LineWidth',1.6,'DisplayName',sprintf('t_{max}=%.3g h',B.tmax_hours(i)));
                if isfinite(B.t_crack(i))
                    [~,ic] = min(abs(B.tvec{i} - B.t_crack(i)));
                    plot(B.tvec{i}(ic)/3600, B.CLtipv{i}(ic), 'o', ...
                        'Color', cmB(i+1,:), 'MarkerFaceColor', cmB(i+1,:), ...
                        'MarkerSize',6,'HandleVisibility','off');
                end
            end
        end
        xlabel('t [h]');
        ylabel('C_L^{tip} [mol m^{-3}]');
        title('Crack-tip hydrogen history (markers: initiation)');
        legend('Location','best','NumColumns',2);

        subplot(1,2,2); hold on; grid on; box on;
        for i = 1:numel(B.tmax)
            if ~isempty(B.CLv{i}) && ~isempty(B.tvec{i})
                plot(B.tvec{i}/3600, B.CLv{i}, '-', 'Color', cmB(i+1,:), ...
                    'LineWidth',1.6,'DisplayName',sprintf('t_{max}=%.3g h',B.tmax_hours(i)));
                if isfinite(B.t_crack(i))
                    [~,ic] = min(abs(B.tvec{i} - B.t_crack(i)));
                    plot(B.tvec{i}(ic)/3600, B.CLv{i}(ic), 'o', ...
                        'Color', cmB(i+1,:), 'MarkerFaceColor', cmB(i+1,:), ...
                        'MarkerSize',6,'HandleVisibility','off');
                end
            end
        end
        xlabel('t [h]');
        ylabel('Mean C_L [mol m^{-3}]');
        title('Domain-averaged hydrogen history (markers: initiation)');
        legend('Location','best','NumColumns',2);
        savefig_all(fig2, figdir, 'Fig_rate_controlled_CLtip');
        savefig_all(fig2, figdir, 'Fig_groupB_rate_hydrogen_histories');
        close(fig2);
    end

    okBLocal = okB & (isfinite(B.CLtip_at_crack) | isfinite(B.Cmax_at_crack));
    if any(okBLocal)
        fig2b = figure('Name','GroupB_LocalH_AtInitiation','Color','w','Visible','off', ...
            'Position',[100 100 1120 460]);

        subplot(1,2,1); hold on; grid on; box on;
        plot(B.Lam(okBLocal), B.CLtip_at_crack(okBLocal), 's-', ...
            'Color', orangeB, 'LineWidth',2,'MarkerSize',7, ...
            'MarkerFaceColor',orangeB,'DisplayName','C_L^{tip}');
        plot(B.Lam(okBLocal), B.Cmax_at_crack(okBLocal), 'o--', ...
            'Color', gray0, 'LineWidth',1.8,'MarkerSize',6, ...
            'MarkerFaceColor','w','DisplayName','C_L^{max}');
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1,'DisplayName','\Lambda=1');
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('Local C_L at initiation [mol m^{-3}]');
        title('Local hydrogen metrics at initiation');
        legend('Location','best');

        subplot(1,2,2); hold on; grid on; box on;
        plot(B.tmax_hours(okBLocal), B.CLtip_at_crack(okBLocal), 's-', ...
            'Color', orangeB, 'LineWidth',2,'MarkerSize',7, ...
            'MarkerFaceColor',orangeB,'DisplayName','C_L^{tip}');
        plot(B.tmax_hours(okBLocal), B.Cmax_at_crack(okBLocal), 'o--', ...
            'Color', gray0, 'LineWidth',1.8,'MarkerSize',6, ...
            'MarkerFaceColor','w','DisplayName','C_L^{max}');
        xlabel('Loading duration t_{max} [h]');
        ylabel('Local C_L at initiation [mol m^{-3}]');
        title('Rate-controlled local exposure');
        legend('Location','best');

        savefig_all(fig2b, figdir, 'Fig_groupB_rate_local_H_at_initiation');
        close(fig2b);
    end

    okAbs = isfinite(B.t_crack) | isfinite(B0.t_crack);
    if any(okAbs)
        fig3 = figure('Name','RateControlled_Baselines','Color','w','Visible','off', ...
            'Position',[100 100 780 460]);
        hold on; grid on; box on;
        plot(B.tmax_hours, B.t_crack/3600, 's-', 'Color', orangeB, ...
            'LineWidth',2,'MarkerFaceColor',orangeB,'DisplayName','H-degraded');
        plot(B0.tmax_hours, B0.t_crack/3600, 'o--', 'Color', gray0, ...
            'LineWidth',2,'MarkerFaceColor',[1 1 1],'DisplayName','rate-specific no-H');
        xlabel('Loading duration t_{max} [h]');
        ylabel('Crack initiation time [h]');
        title('Absolute initiation times after rate-control redesign');
        legend('Location','best');
        savefig_all(fig3, figdir, 'Fig_rate_controlled_baselines');
        savefig_all(fig3, figdir, 'Fig_groupB_rate_specific_baselines');
        close(fig3);
    end

    if any(okA)
        fig4 = figure('Name','GroupA_Lambda','Color','w','Visible','off', ...
            'Position',[100 100 780 460]);
        hold on; grid on; box on;
        plot(A.Lam(okA), A.t_crack(okA)/3600, 'o-', 'Color', blueA, ...
            'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',blueA);
        xline(1,':','Color',[0.2 0.2 0.2],'LineWidth',1.1);
        set(gca,'XScale','log','FontSize',10);
        xlabel('\Lambda = \tau_D / \tau_\sigma');
        ylabel('Crack initiation time [h]');
        title(sprintf('Group A with L = %.1f mm', base.L_diff*1e3));
        savefig_all(fig4, figdir, 'Fig_groupA_Lambda_L2mm');
        close(fig4);
    end

    if any(okA)
        rep_ids = [numel(A.DL), round(numel(A.DL)/2), 1];
        rep_ids = unique(rep_ids, 'stable');
        fig5 = figure('Name','GroupA_DiffusionFront_Revised','Color','w','Visible','off', ...
            'Position',[100 100 780 620]);
        colors = lines(numel(rep_ids));
        yyaxis left; hold on; grid on; box on;
        for k = 1:numel(rep_ids)
            i = rep_ids(k);
            if ~isempty(A.tvec{i}) && ~isempty(A.ddv{i})
                plot(A.tvec{i}/3600, A.ddv{i}*1e3, '-', ...
                    'Color', colors(k,:), 'LineWidth',2, ...
                    'DisplayName',sprintf('\\delta_{diff}, \\Lambda=%.3g', A.Lam(i)));
            end
        end
        yline(base.l/2*1e3, ':', 'Color', [0.25 0.25 0.25], ...
            'LineWidth',1.3,'DisplayName','l/2');
        yline(base.L_diff*1e3, '-.', 'Color', [0.25 0.25 0.25], ...
            'LineWidth',1.3,'DisplayName','L = source-to-tip');
        ylim([0 base.L_diff*1e3*1.1]);
        ylabel('\delta_{diff} [mm]');

        yyaxis right; hold on;
        for k = 1:numel(rep_ids)
            i = rep_ids(k);
            if ~isempty(A.tvec{i}) && ~isempty(A.LFv{i})
                plot(A.tvec{i}/3600, A.LFv{i}*1e3, '--', ...
                    'Color', colors(k,:), 'LineWidth',2, ...
                    'DisplayName',sprintf('L_{frac}, \\Lambda=%.3g', A.Lam(i)));
            end
        end
        ylabel('L_{frac} [mm]');
        xlabel('Time [h]');
        title('Diffusion-front analysis with L = 2 mm');
        xlim([0 base.tmax/3600]);
        legend('Location','northwest');
        savefig_all(fig5, figdir, 'Fig_groupA_diffusion_front_revised');
        close(fig5);
    end
end
function plot_realtime_fig(physics, tvec, CL_vec, LFrac, diff_depth_vec, params)
    figure(9999); clf;
    subplot(2,3,1);
        physics.PlotNodal("phi",0,"Internal");
        title('\phi锛堟崯浼わ級'); colorbar; caxis([0 1]);
    subplot(2,3,2);
        physics.PlotIP("sh","Internal");
        title('Hydrostatic stress'); colorbar;
    subplot(2,3,3);
        physics.PlotNodal("CL",0,"Internal");
        title('Lattice hydrogen'); colorbar;
    subplot(2,3,4);
        plot(tvec/3600, CL_vec,'b-','LineWidth',1.5);
        xlabel('t [h]'); ylabel('\\bar{C}_L'); title('Mean hydrogen'); grid on;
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
function s = rate_tag(hours_value)
    s = sprintf('%.3g', hours_value);
    s = strrep(s, '.', 'p');
    s = strrep(s, '+', '');
    s = strrep(s, '-', 'm');
end

function s = sci2str(v)
    s = strrep(sprintf('%.2e',v),'+','');
    s = strrep(s,'.00','');
end

function savefig_all(fig, figdir, basename)
    set(fig,'PaperPositionMode','auto');
    savefig(fig, char(fullfile(figdir,[basename,'.fig'])));
    print(fig, char(fullfile(figdir,[basename,'.png'])),'-dpng','-r300');
    print(fig, char(fullfile(figdir,[basename,'.eps'])),'-depsc','-r300');
    print(fig, char(fullfile(figdir,[basename,'.svg'])),'-dsvg');
end
