%% validate_naca0012_a10.m
% NACA 0012 validation, alpha = 10 deg  (M = 0.15, Re = 6e6, k-omega SST)
% Reads combined Fluent XY-plot files:
%     cp_a10.xy
%     cf_a10.xy
%     wall_yplus_a10.xy
% Automatically detects & plots Gregory & O'Reilly experimental Cp from:
%     CP_Gregory_expdata.dat
%
% Works for alpha = 15 deg too: just change alpha = 15.

clear; clc; close all;

%% ---------------- USER SETTINGS ----------------
alpha     = 10;                       % angle of attack [deg]
ClFluent  = NaN;                      % optional: Cl from your Fluent report
CdFluent  = NaN;                      % optional: Cd from your Fluent report
expFile   = 'CP_Gregory_expdata.dat';
expBlocks = [];     % Leave [] to auto-match alpha from headers / suction peak.
                    % Or override manually, e.g. [2] or [2 3].
saveFigs  = true;
%% -----------------------------------------------

switch alpha
    case 0,    refCl = [0 0];           refCd = [0.00808 0.00809];
    case 10,   refCl = [1.0765 1.0840]; refCd = [0.01236 0.01253];
    case 15,   refCl = [1.5068 1.5109]; refCd = [0.02187 0.02275];
    otherwise, refCl = [NaN NaN];       refCd = [NaN NaN];
end

tag = sprintf('a%g', alpha);
fprintf('=== NACA 0012 validation, alpha = %g deg ===\n\n', alpha);

%% ---------- 1) Read CFD data ----------
[xp, cp] = readFluentXY(sprintf('cp_%s.xy', tag));
[xf, cf] = readFluentXY(sprintf('cf_%s.xy', tag));
[xy, yp] = readFluentXY(sprintf('wall_yplus_%s.xy', tag));

xp = max(0, min(1, xp));
xf = max(0, min(1, xf));
xy = max(0, min(1, xy));

fprintf('Points read: Cp = %d | Cf = %d | y+ = %d\n', numel(xp), numel(xf), numel(xy));

[cpMin, iPk] = min(cp);
fprintf('\nCp (CFD)\n');
fprintf('    suction peak          : Cp = %.3f at x/c = %.4f\n', cpMin, xp(iPk));
fprintf('    stagnation Cp (max)   : %.4f  (compressible value ~1.006)\n', max(cp));

%% ---------- 2) Read & Auto-Match Experimental Cp ----------
expPts = {};
if exist(expFile, 'file') == 2
    [blocks, headers] = readBlocksWithHeaders(expFile);
    fprintf('\nExperimental file "%s": %d data block(s)\n', expFile, numel(blocks));
    for b = 1:numel(blocks)
        B = blocks{b};
        fprintf('   block %d: %3d rows | x: %.3f..%.3f | Cp: %.3f..%.3f | header: %s\n', ...
            b, size(B,1), min(B(:,1)), max(B(:,1)), min(B(:,2)), max(B(:,2)), headers{b});
    end

    % Auto-select block(s) if user left expBlocks empty
    if isempty(expBlocks)
        % 1) First try matching alpha value in the block header text
        pat = sprintf('(^|[^0-9])%g([^0-9]|$)', alpha);
        for b = 1:numel(blocks)
            if ~isempty(regexp(headers{b}, pat, 'once'))
                expBlocks(end+1) = b; %#ok<SAGROW>
            end
        end
        % 2) Fallback: pick the block whose min Cp is closest to CFD suction peak
        if isempty(expBlocks) && ~isempty(blocks)
            minCps = cellfun(@(B) min(B(:,2)), blocks);
            [~, bestB] = min(abs(minCps - cpMin));
            expBlocks = bestB;
            fprintf('   -> auto-selected block %d by closest suction peak (min Cp = %.3f)\n', ...
                bestB, minCps(bestB));
        else
            fprintf('   -> auto-selected block(s) %s from header text\n', mat2str(expBlocks));
        end
    end

    for b = 1:numel(expBlocks)
        idx = expBlocks(b);
        if idx < 1 || idx > numel(blocks), continue; end
        E = blocks{idx};
        expPts{end+1} = [E(:,1), E(:,2)]; %#ok<SAGROW>
        fprintf('   loaded block %d: %d points, min Cp = %.3f\n', idx, size(E,1), min(E(:,2)));
    end
else
    fprintf('\n(No experimental file "%s" found: plotting CFD only)\n', expFile);
end

%% ---------- 3) Figure: Cp ----------
figure('Color','w','Position',[60 80 1250 520]);
for p = 1:2
    subplot(1,2,p); hold on; grid on; box on;
    h1 = plot(xp, -cp, 'b.', 'MarkerSize', 8);
    hE = [];
    for b = 1:numel(expPts)
        hE = plot(expPts{b}(:,1), -expPts{b}(:,2), 'rs', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
    end
    xlabel('x/c'); ylabel('-C_p');
    if p == 1
        xlim([0 1.05]);
        title(sprintf('NACA 0012, \\alpha = %g^\\circ: surface pressure coefficient', alpha));
        if isempty(hE)
            legend(h1, {'CFD (upper + lower)'}, 'Location','best');
        else
            legend([h1 hE(1)], {'CFD (upper + lower)', 'Gregory & O''Reilly (exp)'}, 'Location','best');
        end
    else
        xlim([0 0.2]);
        title('Leading-edge zoom');
    end
end
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_cp_%s.png', tag)); end

%% ---------- 4) Figure: Cf ----------
fprintf('\nCf (CFD)\n');
fprintf('    min Cf = %.5f | max Cf = %.5f\n', min(cf), max(cf));
iSep = find(xf > 0.1 & cf < 1e-4, 1);
if isempty(iSep)
    fprintf('    no separation detected (x/c > 0.1)\n');
else
    fprintf('    WARNING: Cf ~ 0 at x/c = %.3f (possible separation)\n', xf(iSep));
end

figure('Color','w','Position',[80 100 760 520]);
plot(xf, cf, 'b.', 'MarkerSize', 8);
grid on; box on; xlim([0 1.05]);
xlabel('x/c'); ylabel('C_f');
legend('CFD (upper + lower)', 'Location', 'northeast');
title(sprintf('NACA 0012, \\alpha = %g^\\circ: skin friction coefficient (k-\\omega SST)', alpha));
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_cf_%s.png', tag)); end

%% ---------- 5) Figure: y+ ----------
fprintf('\ny+ : max = %.3f, mean = %.3f\n', max(yp), mean(yp));
if max(yp) <= 1
    fprintf('    OK: wall-resolved (y+ <= 1 everywhere)\n');
elseif max(yp) <= 5
    fprintf('    Acceptable but check: max y+ between 1 and 5\n');
else
    fprintf('    Too high: reduce the first cell height\n');
end

figure('Color','w','Position',[100 120 760 520]);
plot(xy, yp, 'b.', 'MarkerSize', 8); hold on;
plot([0 1.05], [1 1], 'r--', 'LineWidth', 1.2);
grid on; box on; xlim([0 1.05]); ylim([0 max(1.2, 1.1*max(yp))]);
xlabel('x/c'); ylabel('y^+');
legend('CFD (upper + lower)', 'y^+ = 1', 'Location', 'best');
title(sprintf('NACA 0012, \\alpha = %g^\\circ: wall y^+', alpha));
if saveFigs, print(gcf, '-dpng', '-r300', sprintf('fig_yplus_%s.png', tag)); end

%% ---------- 6) Reference summary ----------
fprintf('\nReference Ranges (NASA TMR SSTm)\n');
if ~isnan(ClFluent), fprintf('    Fluent report: Cl = %.4f\n', ClFluent); end
if ~isnan(CdFluent), fprintf('    Fluent report: Cd = %.5f\n', CdFluent); end
if ~isnan(refCl(1))
    fprintf('    TMR SSTm range: Cl = %.4f .. %.4f, Cd = %.5f .. %.5f\n', ...
        refCl(1), refCl(2), refCd(1), refCd(2));
end
fprintf('\nDone. Saved fig_cp_%s.png, fig_cf_%s.png, and fig_yplus_%s.png\n', tag, tag, tag);

%% ======================= local functions =======================
function [x, y] = readFluentXY(fname)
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
    if isempty(x), error('No numeric data found in %s', fname); end
end

function [blocks, headers] = readBlocksWithHeaders(fname)
    lines = regexp(fileread(fname), '\r?\n', 'split');
    blocks = {};
    headers = {};
    cur = zeros(0,2);
    lastHdr = '';
    for k = 1:numel(lines)
        raw = strtrim(lines{k});
        s = strrep(raw, ',', ' ');
        if isempty(s), continue; end
        v = sscanf(s, '%f');
        if numel(v) >= 2
            cur(end+1,:) = v(1:2)';  %#ok<AGROW>
        else
            if ~isempty(cur)
                blocks{end+1} = cur;      %#ok<AGROW>
                headers{end+1} = lastHdr; %#ok<AGROW>
                cur = zeros(0,2);
            end
            lastHdr = raw;
        end
    end
    if ~isempty(cur)
        blocks{end+1} = cur;
        headers{end+1} = lastHdr;
    end
end