%% Figure 4: eddy buoyancy fluxes in the geopotential and slope-aligned frames
% Reads data/Figure4_EddyFlux.mat, data/Figure4_schematic.png and
% colormaps.mat, and writes figures/Figure4.png.
%   (a, b) Schematic (an image).
%   (c, d) Idealized ridge, model years 16-20: time-mean vertical (c) and
%          slope-normal (d) eddy buoyancy fluxes against height above bottom
%          (HAB); dash-dot, the time-mean top of the bottom boundary layer.
%   (e)    Pacific, 2019-2021: share of the seafloor area deeper than 2000 m
%          where the flux integrated over the bottom 500 m is upward, against
%          seafloor steepness; bars, each steepness bin's share of the area.
% Positions are in cm on the printed page, 17 cm wide; text prints at 7 pt.

here = fileparts(mfilename('fullpath'));
S = load(fullfile(here, 'data', 'Figure4_EddyFlux.mat'));
colors = load(fullfile(here, 'colormaps.mat'));
schematic = imread(fullfile(here, 'data', 'Figure4_schematic.png'));

pageWidth = 17;
rowHeight = 6;                                                % the bottom row of panels
pageHeight = rowHeight + pageWidth * size(schematic, 1) / size(schematic, 2);
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 pageWidth pageHeight]);
axesStyle = {'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 7, 'LineWidth', 0.5, ...
    'TickDir', 'out', 'Box', 'on', 'Layer', 'top', 'TickLabelInterpreter', 'tex', ...
    'LabelFontSizeMultiplier', 1, 'TitleFontSizeMultiplier', 1};
fluxSymbols = {'{\itw}''{\itb}''', '{\itw}_\perp''{\itb}'''};  % time means: overbars added below

%% (a, b) Schematic
ax = axes(fig, 'Units', 'centimeters', 'Position', [0 rowHeight pageWidth pageHeight - rowHeight]);
image(ax, schematic);
axis(ax, 'off');

%% (c, d) Ridge fluxes against height above bottom
R = S.ridge;
X = repmat(R.xKm, 1, size(R.heightAboveBottom, 2));
fluxes = {R.verticalFlux, R.slopeNormalFlux};
titles = {'Vertical eddy buoyancy flux', 'Slope-normal eddy buoyancy flux'};
boxes = [1.15 3.26 5.4 1.62; 1.15 1.08 5.4 1.62];
sections = gobjects(1, 2);
for c = 1:2
    ax = axes(fig, axesStyle{:}, 'Position', boxes(c, :));
    hold(ax, 'on');
    pcolor(ax, X, R.heightAboveBottom, 1e9 * fluxes{c});
    shading(ax, 'interp');
    colormap(ax, colors.balance81);
    clim(ax, [-4 4]);
    plot(ax, R.xKm, R.bblHeight, '-.', 'Color', [0.15 0.15 0.15], 'LineWidth', 0.7);
    set(ax, 'XLim', [0 600], 'YLim', [0 400], 'XTick', 0:150:600, 'YTick', 0:100:400);
    if c == 1, ax.XTickLabel = {}; end
    ylabel(ax, 'HAB (m)');
    title(ax, panel_title(char('b' + c), titles{c}));
    symbol = text(ax, 0.975, 0.92, fluxSymbols{c}, 'Units', 'normalized', ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontName', 'Arial', ...
        'FontSize', 7, 'BackgroundColor', 'w', 'Margin', 1.5, 'EdgeColor', [0.55 0.55 0.55], 'LineWidth', 0.3);
    overbar(fig, symbol, [0 1]);
    sections(c) = ax;
end
xlabel(sections(2), 'Distance from ridge crest (km)');
fluxBar = colorbar(sections(2), 'eastoutside', 'Units', 'centimeters', 'Position', [6.75 1.08 0.18 3.8]);
set(fluxBar, 'FontName', 'Arial', 'FontSize', 7, 'LineWidth', 0.5, 'TickDirection', 'out', 'Ticks', -4:2:4);
set(fluxBar.Label, 'String', '10^{-9} m^2 s^{-3}', 'FontName', 'Arial', 'FontSize', 7);
sections(2).Position = boxes(2, :);                           % the colour bar can shrink its axes

%% (e) Pacific flux signs against seafloor steepness
P = S.pacific;
ax = axes(fig, axesStyle{:}, 'Position', [9.05 1.08 5.9 3.8]);
xLimits = [P.steepnessLower(1) P.steepnessUpper(end)];
share = 100 * P.areaShare;
shareTop = max(share) / 0.6;                                  % the tallest bar fills 60% of the axes
fractionLimits = [25 85];
yyaxis(ax, 'left');
hold(ax, 'on');
barTop = fractionLimits(1) + share.' / shareTop * diff(fractionLimits);
bars = patch(ax, [P.steepnessLower.'; P.steepnessUpper.'; P.steepnessUpper.'; P.steepnessLower.'], ...
    [repmat(fractionLimits(1), 2, numel(share)); barTop; barTop], [0.45 0.6 0.75], ...
    'FaceAlpha', 0.3, 'EdgeColor', 'w', 'LineWidth', 0.3);
plot(ax, xLimits, [50 50], '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.9);
curveColors = [1 0.41 0.16; 0.49 0.18 0.56];                  % vertical, slope-normal
fractions = 100 * [P.upwardFractionVertical P.upwardFractionSlopeNormal];
curves = gobjects(1, 2);
for c = 1:2
    curves(c) = plot(ax, P.steepnessCenter, fractions(:, c), 'o-', 'LineWidth', 1, ...
        'MarkerSize', 2.8, 'Color', curveColors(c, :), 'MarkerFaceColor', [0.2 0.2 0.2], ...
        'MarkerEdgeColor', [0.2 0.2 0.2]);
end
set(ax, 'XScale', 'log', 'XLim', xLimits, 'YLim', fractionLimits, 'XTick', 10.^(-3:-1), ...
    'YTick', 30:10:80, 'XGrid', 'on', 'YGrid', 'on', 'XMinorGrid', 'on', 'GridAlpha', 0.12, ...
    'MinorGridAlpha', 0.08, 'MinorGridLineStyle', '-', 'XMinorTick', 'on');
ax.YAxis(1).Color = [0.15 0.15 0.15];
ylabel(ax, 'Positive-flux area fraction (%)');
xlabel(ax, 'Seafloor steepness |\nabla{\ith}|');
yyaxis(ax, 'right');
set(ax, 'YLim', [0 shareTop], 'YTick', 0:5:15);
ax.YAxis(2).Color = 0.75 * [0.45 0.6 0.75];
ylabel(ax, 'Area share (%)');
yyaxis(ax, 'left');
title(ax, panel_title('e', 'Flux signs in the Pacific simulation'));
ax.Title.Units = 'centimeters';
ax.Title.HorizontalAlignment = 'left'; ax.Title.VerticalAlignment = 'bottom';
ax.Title.Position = [0 3.8 + 0.49 0];                         % room for the legend row below it
for c = 1:2                                                   % (c, d) titles at their left edge
    t = sections(c).Title; t.Units = 'centimeters';
    t.HorizontalAlignment = 'left'; t.VerticalAlignment = 'bottom';
    t.Position = [0 boxes(c, 4) + 0.07 0];
end
text(ax, boxes(1, 1) - 9.05, ax.Title.Position(2), panel_title('', 'Flux signs in the Ridge simulation'), ...
    'Units', 'centimeters', 'VerticalAlignment', 'bottom', 'FontName', 'Arial', 'FontSize', 7);

% Legend: one row above (e), each flux symbol with its overbar.
labels = {['Vertical flux ' fluxSymbols{1}], ['Slope-normal flux ' fluxSymbols{2}]};
legendAxes = axes(fig, 'Units', 'centimeters', 'Position', [9.05 4.95 5.9 0.34], ...
    'XLim', [0 5.9], 'YLim', [0 0.34], 'Visible', 'off');
hold(legendAxes, 'on');
x0 = 0;
for c = 1:2
    plot(legendAxes, x0 + [0 0.5], 0.157 * [1 1], '-', 'Color', curveColors(c, :), 'LineWidth', 1);
    plot(legendAxes, x0 + 0.25, 0.157, 'o', 'MarkerSize', 2.8, 'MarkerFaceColor', [0.2 0.2 0.2], ...
        'MarkerEdgeColor', [0.2 0.2 0.2]);
    entry = text(legendAxes, x0 + 0.6, 0.157, labels{c}, 'VerticalAlignment', 'middle', ...
        'FontName', 'Arial', 'FontSize', 7);
    overbar(fig, entry, symbol_span(entry, fluxSymbols{c}));
    entry.Units = 'data';
    x0 = entry.Extent(1) + entry.Extent(3) + 0.25;
end

unicode_minus(fig);
outDir = fullfile(here, 'figures');
if ~isfolder(outDir), mkdir(outDir); end
set(fig, 'PaperUnits', 'centimeters', 'PaperSize', [pageWidth pageHeight], ...
    'PaperPosition', [0 0 pageWidth pageHeight], 'InvertHardcopy', 'off');
print(fig, fullfile(outDir, 'Figure4.png'), '-dpng', '-r600');
fprintf('Saved %s\n', fullfile(outDir, 'Figure4.png'));

%% Local functions
function value = panel_title(letter, description)
% Bold 8-pt letter and 7-pt title. MATLAB draws \fontsize runs 1.1 times
% larger in raster output, hence the division.
value = sprintf('\\fontsize{%g}\\bf%s\\fontsize{%g}  %s', 8 / 1.1, letter, 7 / 1.1, description);
if isempty(letter), value = sprintf('\\fontsize{%g}\\bf%s', 7 / 1.1, description); end
end

function span = symbol_span(t, symbol)
% Where the trailing symbol sits in a text, as fractions of its width.
full = t.Extent(3);
probe = text(t.Parent, 0, 0, t.String(1:end - numel(symbol)), 'FontName', t.FontName, ...
    'FontSize', t.FontSize, 'Units', t.Units, 'Visible', 'off');
span = [probe.Extent(3) / full 1];
delete(probe);
end

function overbar(fig, t, span)
% A thin line over part of a text (span: fractions of its width): the
% time-mean bar over a flux symbol, which MATLAB's TeX cannot draw.
drawnow;
ax = t.Parent; units = ax.Units; ax.Units = 'centimeters'; box = ax.Position; ax.Units = units;
textUnits = t.Units; t.Units = 'normalized'; e = t.Extent; t.Units = textUnits;
x = box(1) + (e(1) + span * e(3)) * box(3);
x = x + [0.06 -0.06] * diff(x);
y = box(2) + (e(2) + 0.97 * e(4)) * box(4);
page = fig.Position(3:4);
overlay = axes(fig, 'Units', 'centimeters', 'Position', [0 0 page], 'XLim', [0 page(1)], ...
    'YLim', [0 page(2)], 'Visible', 'off', 'HitTest', 'off');
line(overlay, x, [y y], 'Color', 'k', 'LineWidth', 0.5);
end

function unicode_minus(fig)
% Tick labels with U+2212, the typographic minus sign.
for ax = findall(fig, 'Type', 'axes').'
    for ruler = [ax.XAxis(:); ax.YAxis(:)].'
        if isempty(ruler.TickLabels), continue, end
        ruler.TickValues = ruler.TickValues;
        ruler.TickLabels = strrep(ruler.TickLabels, '-', char(8722));
    end
end
for colorBar = findall(fig, 'Type', 'colorbar').'
    colorBar.Ticks = colorBar.Ticks;
    colorBar.TickLabels = strrep(colorBar.TickLabels, '-', char(8722));
end
end
