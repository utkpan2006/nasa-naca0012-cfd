%% validate_naca0012_a0.m
% NACA 0012 validation, alpha = 0 deg  (M = 0.15, Re = 6e6, k-omega SST)
% Reads the Fluent XY-plot files in the current folder:
%     cp_a0.xy   cf_a0.xy   wall_yplus_a0.xy
% Optional experimental Cp (Gregory & O'Reilly, from the NASA TMR page):
%     CP_Gregory_expdata.dat
% Produces 3 figures (PNG) and prints a summary in the Command Window.

clear; clc; close all;

%% ---------------- USER SETTINGS ----------------
alpha    = 0;                        % angle of attack [deg]
cpFile   = 'cp_a0.xy';
cfFile   = 'cf_a0.xy';
ypFile   = 'wall_yplus_a0.xy';
expFile  = 'CP_Gregory_expdata.dat'; % leave file absent to skip experiment
expBlock = 1;                        % which data block of expFile is alpha = 0
                                     % (run once and read the printed block list)
ClFluent = -0.000631079;             % from your Fluent report
CdFluent = NaN;                      % type your Cd here when you have it
saveFigs = true;
%% -----------------------------------------------

fprintf('=== NACA 0012 validation, alpha = %g deg ===\n\n', alpha);

%% ---------- 1) Pressure coefficient ----------
[xcp, cp] = readFluentXY(cpFile);
[xcp, idx] = sort(xcp);  cp = cp(idx);
[xcpU, cpU] = collapseTies(xcp, cp);          % one value per x (upper/lower averaged)

fprintf('Cp: %d points, x = %.4f ... %.4f\n', numel(xcp), min(xcp), max(xcp));
fprintf('    max Cp (stagnation, should be ~ +1)   = %.4f\n', max(cp));
fprintf('    min Cp (suction peak at alpha = 0)    = %.4f\n', min(cp));

% Upper/lower symmetry check (nodes with identical x)
tie = diff(xcp) < 1e-7;
if any(tie)
    d = abs(diff(cp));
    fprintf('    upper/lower asymmetry, max |dCp|      = %.2e\n', max(d(tie)));
end

% Experimental data (optional)
haveExp = false;
if exist(expFile, 'file') == 2
    blocks = readBlocks(expFile);
    fprintf('\nExperimental file "%s": %d data block(s)\n', expFile, numel(blocks));
    for b = 1:numel(blocks)
        B = blocks{b};
        fprintf('   block %d: %3d rows | col1 %.3f..%.3f | col2 %.3f..%.3f | first row [%g %g]\n', ...
            b, size(B,1), min(B(:,1)), max(B(:,1)), min(B(:,2)), max(B(:,2)), B(1,1), B(1,2));
    end
    if expBlock <= numel(blocks)
        E = blocks{expBlock};
        xe = E(:,1);  cpe = E(:,2);
        haveExp = true;
        fprintf('   using block %d as alpha = %g deg (change expBlock if wrong)\n', expBlock, alpha);
    else
        fprintf('   expBlock = %d does not exist, plotting CFD only\n', expBlock);
    end
else
    fprintf('\n(No experimental file "%s" found: plotting CFD only)\n', expFile);
end

figure('Color','w','Position',[100 100 760 520]);
plot(xcp, -cp, 'b.', 'MarkerSize', 8, 'DisplayName', 'CFD (k-\omega SST)'); hold on;
if haveExp
    plot(xe, -cpe, 'rs', 'MarkerSize', 6, 'MarkerFaceColor', 'r', ...
        'DisplayName', 'Gregory & O''Reilly (Re = 3e6)');
    ok = xe >= min(xcpU) & xe <= max(xcpU);
    cpc = interp1(xcpU, cpU, xe(ok), 'linear');
    err = cpc - cpe(ok);
    fprintf('\nCp comparison with experiment (%d points): RMS error = %.4f, max |error| = %.4f\n', ...
        nnz(ok), sqrt(mean(err.^2)), max(abs(err)));
end
grid on; box on;
xlabel('x/c'); ylabel('-C_p');
title(sprintf('NACA 0012, \\alpha = %g^\\circ: surface pressure coefficient', alpha));
legend('Location','best');
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_cp_a%g.png', alpha)); end

%% ---------- 2) Skin friction coefficient ----------
[xcf, cf] = readFluentXY(cfFile);
[xcf, idx] = sort(xcf);  cf = cf(idx);
[xcfU, cfU] = collapseTies(xcf, cf);

fprintf('\nCf: %d points\n', numel(xcf));
fprintf('    min Cf = %.5f   (must be > 0 everywhere: attached flow)\n', min(cf));
fprintf('    max Cf = %.5f at x = %.4f\n', max(cf), xcf(find(cf == max(cf), 1)));
fprintf('    Cf at x = 0.5 : %.5f\n', interp1(xcfU, cfU, 0.5));
Cdf = 2 * trapz(xcfU, cfU);                     % both surfaces, cos(theta) ~ 1
fprintf('    approx. friction drag (2*int Cf dx)   = %.5f\n', Cdf);

figure('Color','w','Position',[120 120 760 520]);
plot(xcf, cf, 'b.', 'MarkerSize', 8); grid on; box on;
xlabel('x/c'); ylabel('C_f');
title(sprintf('NACA 0012, \\alpha = %g^\\circ: skin friction coefficient (k-\\omega SST)', alpha));
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_cf_a%g.png', alpha)); end

%% ---------- 3) Wall y+ ----------
[xyp, yp] = readFluentXY(ypFile);
[xyp, idx] = sort(xyp);  yp = yp(idx);

fprintf('\ny+: max = %.3f, mean = %.3f, share of nodes with y+ < 1 = %.1f %%\n', ...
    max(yp), mean(yp), 100*mean(yp < 1));
if max(yp) <= 1
    fprintf('    OK: wall-resolved (y+ <= 1 everywhere)\n');
elseif max(yp) <= 5
    fprintf('    Acceptable but check: max y+ between 1 and 5\n');
else
    fprintf('    Too high: reduce the first cell height\n');
end

figure('Color','w','Position',[140 140 760 520]);
plot(xyp, yp, 'b.', 'MarkerSize', 8); hold on;
yline(1, 'r--', 'y^+ = 1'); grid on; box on;
xlabel('x/c'); ylabel('y^+');
title(sprintf('NACA 0012, \\alpha = %g^\\circ: wall y^+', alpha));
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_yplus_a%g.png', alpha)); end

%% ---------- 4) Forces ----------
fprintf('\nForces (Fluent): Cl = %.6f  (should be ~ 0 for a symmetric airfoil at 0 deg)\n', ClFluent);
if ~isnan(CdFluent)
    fprintf('                 Cd = %.5f  (friction part ~ %.5f, remainder = pressure drag)\n', CdFluent, Cdf);
end
fprintf('\nDone.\n');

%% ======================= local functions =======================
function [x, y] = readFluentXY(fname)
% Reads a Fluent XY-plot file: keeps every line with exactly two numbers.
    if exist(fname, 'file') ~= 2
        error('File not found: %s (is MATLAB in the right folder?)', fname);
    end
    lines = regexp(fileread(fname), '\r?\n', 'split');
    x = zeros(0,1);  y = zeros(0,1);
    for k = 1:numel(lines)
        s = strrep(strtrim(lines{k}), ',', ' ');
        if isempty(s), continue; end
        v = sscanf(s, '%f');
        if numel(v) == 2
            x(end+1,1) = v(1);  %#ok<AGROW>
            y(end+1,1) = v(2);  %#ok<AGROW>
        end
    end
    if isempty(x)
        error('No numeric data found in %s', fname);
    end
end

function blocks = readBlocks(fname)
% Splits a text data file into blocks of numeric rows (first two columns).
% A block ends at any non-numeric text line (header, zone title, ...).
    lines = regexp(fileread(fname), '\r?\n', 'split');
    blocks = {};
    cur = zeros(0,2);
    for k = 1:numel(lines)
        s = strrep(strtrim(lines{k}), ',', ' ');
        if isempty(s), continue; end
        v = sscanf(s, '%f');
        if numel(v) >= 2
            cur(end+1,:) = v(1:2)';  %#ok<AGROW>
        elseif ~isempty(cur)
            blocks{end+1} = cur;     %#ok<AGROW>
            cur = zeros(0,2);
        end
    end
    if ~isempty(cur), blocks{end+1} = cur; end
end

function [xu, yu] = collapseTies(x, y)
% Average the values that share (almost) the same x (upper and lower surface).
    xr = round(x, 7);
    [xu, ~, ic] = unique(xr);
    yu = accumarray(ic, y, [], @mean);
end