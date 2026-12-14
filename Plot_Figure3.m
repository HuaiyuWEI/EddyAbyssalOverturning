%% Figure 3: prograde bottom flow and the near-bottom buoyancy budget in the Pacific
% Reads data/Figure3_Pacific.mat and colormaps.mat, and writes
% figures/Figure3.png.
%   (a)    Instantaneous cyclonic relative vorticity, zeta*sgn(f), of the
%          surface boundary layer (SBL) flow, 1 January 2021 00:00 UTC, on a
%          sheet lifted above the ocean.
%   (b)    2019-2021 mean prograde velocity averaged over the bottom boundary
%          layer (BBL), drawn on the seafloor (relief exaggerated 40-fold).
%   (c)    Area-weighted distribution of (b) over the seafloor deeper than
%          2000 m.
%   (d, e) Near-bottom buoyancy budgets against height above bottom over the
%          local BBL thickness: the Pacific (seafloor deeper than 2000 m
%          under prograde BBL flow) and the idealized ridge.
% The scene is drawn in the model's own grid coordinates (a rotated conformal
% projection): grid index times the mean grid spacing, in km. The layout is
% set in an 18.3-cm frame and exported 17 cm wide, so text prints at 7 pt.

here = fileparts(mfilename('fullpath'));
S = load(fullfile(here, 'data', 'Figure3_Pacific.mat'));
colors = load(fullfile(here, 'colormaps.mat'));
G = S.domain;
[Nx, Ny] = size(G.depth);
spacing = G.spacingKm;
X = (0:Nx - 1).' * spacing;
Y = (0:Ny - 1) * spacing;

%% Layout (cm in the 18.3-cm frame) and view
figureSize = [18.3 11.9];
printWidth = 17;
style = figure_style(figureSize(1) / printWidth);
sceneBox = [0.52 0.82 12.5 10.81];             % the 3-D scene, (a) and (b)
insetBox = [7.3 1.22 5.5 1.1];                 % (c)
budgetBoxes = [13.75 5.35 2.4 3.3; 13.75 1.2 2.4 3.3];   % (d), (e)
legendBottom = 9.3;                            % the budgets' shared legend
planeHeight = 8500;                            % the SBL sheet, plotted km above sea level
exaggeration = 40;                             % seafloor relief
viewAngles = [-15 33];                         % azimuth, elevation (degrees)
cameraDistance = 3;                            % in scene diagonals
stride = 3;                                    % seafloor mesh every 3rd grid point (colours stay full resolution)
titleXY = [200 10500];                         % layer titles over Asia (plotted km)
barX = [15700 19400]; barY = [9800 10200];     % colour bars over North America
vorticityLimit = 2;                            % 1e-5 1/s
progradeLimit = 4;                             % cm/s

%% Fields as colour images
vorticity = double(S.surfaceVorticity) / 1e-5;         % 1e-5 1/s, at psi points
prograde = 100 * double(S.bblProgradeVelocity);         % cm/s
landPsi = corners(double(G.mask)) < 1;
rgbSurface = field_rgb(vorticity, landPsi, colors.balance256, vorticityLimit, style);
rgbBottom = field_rgb(prograde, ~G.mask, colors.PuOr100, progradeLimit, style);

% (c): area-weighted over the seafloor deeper than 2000 m.
deep = G.mask & G.depth > 2000 & isfinite(prograde);
deepValue = prograde(deep);
deepWeight = double(G.cellArea(deep)) / sum(double(G.cellArea(deep)));
deepMean = sum(deepWeight .* deepValue);
deepPrograde = sum(deepWeight(deepValue > 0));
fprintf('Seafloor deeper than 2000 m: %.1f%% of the area prograde, mean %+.2f cm/s\n', ...
    100 * deepPrograde, deepMean);

%% The 3-D scene
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 figureSize], 'Renderer', 'opengl');
ax = axes(fig, 'Units', 'centimeters', 'Position', sceneBox);
hold(ax, 'on');

% Seafloor: subsampled relief, full-resolution colours, land a flat sheet at
% sea level. Arrays are transposed so the surface normals point up.
ii = stride_index(Nx, stride);
jj = stride_index(Ny, stride);
[XB, YB] = ndgrid(X(ii), Y(jj));
ZB = -double(G.depth(ii, jj)) / 1e3 * exaggeration;     % plotted km
ZB(~G.mask(ii, jj)) = 0;
surface(ax, XB.', YB.', ZB.', 'CData', permute(rgbBottom, [2 1 3]), 'FaceColor', 'texturemap', ...
    'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.45, ...
    'DiffuseStrength', 0.55, 'SpecularStrength', 0, 'BackFaceLighting', 'unlit');
edge_line(ax, XB, YB, ZB, style);
draw_contours(ax, double(G.mask), 0.5, spacing, 5, style.coast, style.coastLineWidth);

% SBL sheet (its psi-point image spans half a cell inside the rho grid).
xs = [X(1) X(end)] + [0.5 -0.5] * spacing;
ys = [Y(1) Y(end)] + [0.5 -0.5] * spacing;
[XS, YS] = ndgrid(xs, ys);
surface(ax, XS, YS, planeHeight * ones(2), 'CData', rgbSurface, 'FaceColor', 'texturemap', ...
    'EdgeColor', 'none', 'FaceLighting', 'none');
lift = planeHeight + 5;                        % lines just above the sheet
draw_contours(ax, double(G.mask), 0.5, spacing, lift, style.coast, style.coastLineWidth);
draw_contours(ax, double(G.lon), 120:30:300, spacing, lift, style.graticule, style.graticuleLineWidth, G.mask);
draw_contours(ax, double(G.lat), -40:20:60, spacing, lift, style.graticule, style.graticuleLineWidth, G.mask);
plot3(ax, xs([1 2 2 1 1]), ys([1 1 2 2 1]), lift * ones(1, 5), 'k', 'LineWidth', style.sheetFrameLineWidth);

% Dashed posts from the sheet's corners down to the seafloor's, except at the
% corner nearest the camera, where the post would cross the seafloor layer.
postX = xs([1 2 2 1]);
postY = ys([1 1 2 2]);
postBottom = [ZB(1, 1) ZB(end, 1) ZB(end, end) ZB(1, end)];
[~, nearest] = max(postX * sind(viewAngles(1)) - postY * cosd(viewAngles(1)));
for c = setdiff(1:4, nearest)
    plot3(ax, postX([c c]), postY([c c]), [planeHeight postBottom(c)], '--', ...
        'Color', style.graticule, 'LineWidth', style.lineWidth);
end

% Light from the northwest, a weaker fill light from the southeast; then the
% camera, pulled in to cameraDistance scene diagonals for a perspective view.
light(ax, 'Style', 'infinite', 'Position', [-0.6 0.8 1]);
light(ax, 'Style', 'infinite', 'Position', [0.6 -0.8 0.6], 'Color', 0.5 * [1 1 1]);
view(ax, viewAngles);
daspect(ax, [1 1 1]);
axis(ax, 'tight', 'off');
camproj(ax, 'perspective');
diagonal = norm([diff(xlim(ax)) diff(ylim(ax)) diff(zlim(ax))]);
viewer = [sind(viewAngles(1)) * cosd(viewAngles(2)), -cosd(viewAngles(1)) * cosd(viewAngles(2)), sind(viewAngles(2))];
ax.CameraPosition = ax.CameraTarget + cameraDistance * diagonal * viewer;

% Labels on land, turned to the sheets' east-west edges on screen.
graticule_labels(ax, double(G.lon), double(G.lat), X, Y, lift, style);
for layer = 1:2
    if layer == 1
        z = planeHeight + 10;
        snapshot = datetime(S.surfaceVorticityTime, 'InputFormat', 'yyyy-MM-dd HH:mm');
        label = [panel_letter('a', style) 'SBL\rm, ' char(string(snapshot, 'd MMM yyyy'))];
        barStyle = style;
        barStyle.barLabelGap = style.barLabelGap + 1;      % one tick lower: clears the "2" label
        draw_bar(ax, colors.balance256, vorticityLimit, barX, barY, z, ...
            ['\zeta' char(183) 'sgn(f) (10^{-5} s^{-1})'], barStyle);
    else
        z = 10;
        label = [panel_letter('b', style) 'BBL\rm, 2019' char(8211) '2021'];
        draw_bar(ax, colors.PuOr100, progradeLimit, barX, barY, z, {'Prograde velocity', '(cm s^{-1})'}, style);
    end
    anchor = toward_camera(ax, [titleXY z]);
    text(ax, anchor(1), anchor(2), anchor(3), label, 'FontName', style.font, 'FontSize', style.fontSize, ...
        'VerticalAlignment', 'top', 'Rotation', screen_angle(ax, [titleXY z]));
end

%% (c), (d), (e)
draw_inset(fig, insetBox, deepValue, deepWeight, deepMean, deepPrograde, colors.PuOr100, ...
    progradeLimit, 'c', 'BBL prograde flow distribution', style);
[budgetAxes, curves] = draw_budget_panel(fig, budgetBoxes(1, :), S.budgetPacific, 'd', 'Pacific', false, style);
draw_budget_panel(fig, budgetBoxes(2, :), S.budgetRidge, 'e', 'Idealized ridge', true, style);
lg = legend(budgetAxes, curves, {'Mixing', 'Residual advection', 'Mean advection', 'Eddy advection'}, ...
    'Box', 'off', 'FontName', style.font, 'FontSize', style.fontSize, 'NumColumns', 1, 'AutoUpdate', 'off');
lg.ItemTokenSize = [16 8] * style.typeScale;
lg.Units = 'centimeters';
lg.Position(1:2) = [budgetBoxes(1, 1) + (budgetBoxes(1, 3) - lg.Position(3)) / 2, legendBottom];

outDir = fullfile(here, 'figures');
if ~isfolder(outDir), mkdir(outDir); end
try                                            % 17 cm wide, as printed (MATLAB R2025a and later)
    exportgraphics(fig, fullfile(outDir, 'Figure3.png'), 'Resolution', 600, 'BackgroundColor', 'white', ...
        'Units', 'centimeters', 'Padding', 0.12, 'Width', printWidth, 'PreserveAspectRatio', 'on');
catch                                          % earlier releases: the same figure at its 18.3-cm layout width
    exportgraphics(fig, fullfile(outDir, 'Figure3.png'), 'Resolution', 600, 'BackgroundColor', 'white');
end
fprintf('Saved %s\n', fullfile(outDir, 'Figure3.png'));

%% Local functions
function style = figure_style(typeScale)
% Sizes as printed, times typeScale (the frame's width over the print width).
style.typeScale = typeScale;
style.font = 'Arial';
style.fontSize = 7 * typeScale;
style.panelFontSize = 8 * typeScale;
style.lineWidth = 0.5 * typeScale;
style.coastLineWidth = 0.3 * typeScale;
style.graticuleLineWidth = 0.35 * typeScale;
style.sheetFrameLineWidth = 0.6 * typeScale;
style.outlineLineWidth = 0.4 * typeScale;
style.budgetLineWidths = [2.2 1.3 1 1] * typeScale;   % mixing, residual, mean, eddy advection
style.bracketLineWidth = 0.6 * typeScale;
style.land = [0.80 0.80 0.78];
style.missing = [0.93 0.93 0.93];
style.coast = [0.25 0.25 0.25];
style.graticule = [0.45 0.45 0.45];
style.barLabelGap = 5.5;                              % colour-bar label below the bar, in tick lengths
style.barLabelRowGap = 4.6;                           % and between its rows
style.panelLetterGap = 0.1;                           % (d), (e): letter right edge left of the axes (cm)
style.letterRaise = 0.2;                              % letter baseline above the axes (cm)
style.titleRaise = 0.07;                              % title baseline above the axes (cm)
end

function c = corners(r)
% Average of the four rho points around each psi point.
c = 0.25 * (r(1:end-1, 1:end-1) + r(2:end, 1:end-1) + r(1:end-1, 2:end) + r(2:end, 2:end));
end

function index = stride_index(n, stride)
% About every stride-th index from 1 to n, evenly spaced.
index = unique(round(linspace(1, n, ceil((n - 1) / stride) + 1)));
end

function rgb = field_rgb(field, land, cmap, limit, style)
% Colour image over [-limit, limit] (saturating), land grey, undefined ocean light grey.
n = size(cmap, 1);
index = min(max(round((field + limit) / (2 * limit) * (n - 1)) + 1, 1), n);
index(isnan(field)) = 1;
rgb = zeros([size(field) 3]);
for c = 1:3
    channel = reshape(cmap(index, c), size(field));
    channel(isnan(field)) = style.missing(c);
    channel(land) = style.land(c);
    rgb(:, :, c) = channel;
end
end

function draw_contours(ax, field, levels, spacing, z, color, width, keep)
% Contours of a rho-point field (grid index -> plotted km) as one line at
% height z; keep (logical, rho points) drops vertices whose nearest point is false.
if isscalar(levels), levels = [levels levels]; end
C = contourc(field.', levels);
xy = nan(2, 0);
column = 1;
while column < size(C, 2)
    count = C(2, column);
    xy = [xy, C(:, column + (1:count)), nan(2, 1)]; %#ok<AGROW>
    column = column + count + 1;
end
if nargin > 7
    finite = find(all(isfinite(xy), 1));
    index = sub2ind(size(keep), round(xy(1, finite)), round(xy(2, finite)));
    xy(:, finite(~keep(index))) = NaN;
end
plot3(ax, (xy(1, :) - 1) * spacing, (xy(2, :) - 1) * spacing, z * ones(1, size(xy, 2)), ...
    'Color', color, 'LineWidth', width);
end

function edge_line(ax, XB, YB, ZB, style)
% The seafloor surface's boundary, a closed loop.
x = [XB(:, 1); XB(end, :).'; flipud(XB(:, end)); fliplr(XB(1, :)).'];
y = [YB(:, 1); YB(end, :).'; flipud(YB(:, end)); fliplr(YB(1, :)).'];
z = [ZB(:, 1); ZB(end, :).'; flipud(ZB(:, end)); fliplr(ZB(1, :)).'];
plot3(ax, x, y, z + 2, 'Color', style.coast, 'LineWidth', style.outlineLineWidth);
end

function graticule_labels(ax, lon, lat, X, Y, z, style)
% Longitudes along the sheet's southern edge, latitudes along its western
% edge, turned to the sheet's edges on screen, on a white background.
gap = 350;
labelStyle = {'FontName', style.font, 'FontSize', style.fontSize, 'BackgroundColor', 'w', ...
    'Margin', 0.5 * style.typeScale};
for value = 120:30:270
    i = find(diff(sign(lon(:, 1) - value)) ~= 0, 1);
    if isempty(i), continue, end
    point = [X(i), Y(1) - gap, z];
    anchor = toward_camera(ax, point);
    text(ax, anchor(1), anchor(2), anchor(3), lon_label(value), labelStyle{:}, ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'Rotation', screen_angle(ax, point));
end
for value = -40:20:40
    j = find(diff(sign(lat(1, :) - value)) ~= 0, 1);
    if isempty(j), continue, end
    point = [X(1) - gap, Y(j), z];
    anchor = toward_camera(ax, point);
    text(ax, anchor(1), anchor(2), anchor(3), lat_label(value), labelStyle{:}, ...
        'HorizontalAlignment', 'right', 'Rotation', screen_angle(ax, point));
end
end

function [u, v] = screen_xy(ax, P)
% Screen coordinates of points P (rows, plotted km) for the current camera.
C = ax.CameraPosition;
forward = (ax.CameraTarget - C) / norm(ax.CameraTarget - C);
right = cross(forward, ax.CameraUpVector);
right = right / norm(right);
up = cross(right, forward);
d = P - C;
depth = d * forward.';
u = (d * right.') ./ depth;
v = (d * up.') ./ depth;
end

function angle = screen_angle(ax, P)
% On-screen angle (degrees) of the grid's east-west direction at P.
[u, v] = screen_xy(ax, [P; P + [100 0 0]]);
angle = atan2d(v(2) - v(1), u(2) - u(1));
end

function Q = toward_camera(ax, P)
% P moved toward the camera along its line of sight: the same place on
% screen, but in front of the sheets, so the text is not hidden by them.
direction = ax.CameraPosition - P;
Q = P + 5000 * direction / norm(direction);
end

function label = lon_label(value)
value = mod(value + 180, 360) - 180;
if value == 0 || abs(value) == 180
    label = sprintf('%d%s', abs(value), char(176));
elseif value > 0
    label = sprintf('%d%sE', value, char(176));
else
    label = sprintf('%d%sW', -value, char(176));
end
end

function label = lat_label(value)
if value == 0
    label = ['0' char(176)];
elseif value > 0
    label = sprintf('%d%sN', value, char(176));
else
    label = sprintf('%d%sS', -value, char(176));
end
end

function draw_bar(ax, cmap, limit, x, y, z, label, style)
% A colour bar lying flat on a layer at height z, spanning x by y (plotted
% km); ticks, tick labels and the label rows fall below it.
angle = screen_angle(ax, [mean(x), mean(y), z]);
n = size(cmap, 1);
[XX, YY] = ndgrid(x, y);
surface(ax, XX, YY, z * ones(2), 'CData', repmat(reshape(cmap, [n 1 3]), [1 2 1]), ...
    'FaceColor', 'texturemap', 'EdgeColor', 'none', 'FaceLighting', 'none');
plot3(ax, x([1 2 2 1 1]), y([1 1 2 2 1]), (z + 2) * ones(1, 5), 'k', 'LineWidth', style.lineWidth);
tick = 0.5 * diff(y);
for value = linspace(-limit, limit, 5)
    xt = x(1) + (value + limit) / (2 * limit) * diff(x);
    plot3(ax, [xt xt], y(1) - [0 tick], [z z] + 2, 'k', 'LineWidth', style.lineWidth);
    anchor = toward_camera(ax, [xt, y(1) - 1.4 * tick, z]);
    text(ax, anchor(1), anchor(2), anchor(3), strrep(sprintf('%g', value), '-', char(8722)), ...
        'FontName', style.font, 'FontSize', style.fontSize, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Rotation', angle);
end
% Each label row is its own text, a fixed step below the previous one,
% perpendicular to the text on screen.
P = [mean(x), y(1) - style.barLabelGap * tick, z];
[u, v] = screen_xy(ax, [P; P + [1 0 0]; P - [0 1 0]]);
along = [u(2) - u(1), v(2) - v(1)];
down = [u(3) - u(1), v(3) - v(1)];
step = style.barLabelRowGap * tick * [-(down * along.') / (along * along.'), -1, 0];
rows = cellstr(label);
for r = 1:numel(rows)
    anchor = toward_camera(ax, P + (r - 1) * step);
    text(ax, anchor(1), anchor(2), anchor(3), rows{r}, 'FontName', style.font, ...
        'FontSize', style.fontSize, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'Rotation', angle);
end
end

function label = panel_letter(letter, style)
% Bold 8-pt letter, then bold 7-pt text. MATLAB draws \fontsize runs 1.1
% times larger in raster output, hence the division.
label = sprintf('\\fontsize{%.4g}\\bf%s\\fontsize{%.4g}  ', ...
    style.panelFontSize / 1.1, letter, style.fontSize / 1.1);
end

function draw_inset(fig, position, value, weight, meanValue, fraction, cmap, limit, letter, title_, style)
% Area-weighted histogram (weights sum to 1) over [-limit, limit] in 16
% bars coloured by the colour map; the statistics count every value.
inset = axes(fig, 'Units', 'centimeters', 'Position', position);
hold(inset, 'on');
edges = linspace(-limit, limit, 17);
centres = edges(1:end-1) + diff(edges) / 2;
bin = discretize(value, edges);
inRange = ~isnan(bin);
share = accumarray(bin(inRange), weight(inRange), [numel(centres) 1]) * 100;
n = size(cmap, 1);
bars = bar(inset, centres, share, 1, 'FaceColor', 'flat', 'EdgeColor', 'none');
bars.CData = cmap(round((centres + limit) / (2 * limit) * (n - 1)) + 1, :);
plot(inset, [0 0], [0 max(share)], 'k', 'LineWidth', style.lineWidth);
ticks = linspace(-limit, limit, 5);
set(inset, 'XLim', [-limit limit], 'YLim', [0 1.15 * max(share)], 'XTick', ticks, ...
    'XTickLabel', strrep(compose('%g', ticks), '-', char(8722)), 'TickDir', 'out', ...
    'Box', 'off', 'Color', 'none', 'LineWidth', style.lineWidth, 'FontName', style.font, ...
    'FontSize', style.fontSize);
inset.YAxis.Visible = 'off';
xlabel(inset, 'Mean prograde velocity (cm s^{-1})', 'FontSize', style.fontSize);
text(inset, 0, 1.08, [panel_letter(letter, style) title_], 'Units', 'normalized', ...
    'FontName', style.font, 'FontSize', style.fontSize, 'VerticalAlignment', 'bottom');
text(inset, 0, 0.95, {sprintf('%.0f%% of area prograde', 100 * fraction), ...
    strrep(sprintf('mean %+.1f cm s^{-1}', meanValue), '-', char(8722))}, 'Units', 'normalized', ...
    'FontName', style.font, 'FontSize', style.fontSize, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
end

function [ax, curves] = draw_budget_panel(fig, position, P, letter, titleText, showXLabel, style)
% Buoyancy tendencies (10^-11 m s^-3) against HAB / h_BBL: mixing (thick
% black), residual advection (grey), mean and eddy advection (blue and red
% dashed). Brackets right of the axes mark where mixing changes sign. The
% title is centred over the axes, the letter alone at its left.
limits = [-3 3]; yLimits = [0 3];
ax = axes(fig, 'Units', 'centimeters', 'Position', position);
hold(ax, 'on');
terms = {'mixing', 'residualAdvection', 'meanAdvection', 'eddyAdvection'};
colours = [0.05 0.05 0.05; 0.55 0.55 0.55; 0.16 0.40 0.70; 0.75 0.20 0.20];
lineStyles = {'-', '-', '--', '--'};
curves = gobjects(1, 4);
for k = [2 1 4 3]                              % from the bottom up: residual, mixing, eddy, mean
    curves(k) = plot(ax, 1e11 * P.(terms{k}), P.heightNormalized, lineStyles{k}, ...
        'Color', colours(k, :), 'LineWidth', style.budgetLineWidths(k));
end
plot(ax, [0 0], yLimits, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', style.lineWidth);   % zero line on top
ticks = limits(1):limits(2);
tickLabels = strrep(compose('%g', ticks), '-', char(8722));
if ~showXLabel, tickLabels = repmat({''}, size(tickLabels)); end
set(ax, 'XLim', limits, 'YLim', yLimits, 'XTick', ticks, 'XTickLabel', tickLabels, 'YTick', 0:1:3, ...
    'TickDir', 'out', 'Box', 'on', 'Layer', 'top', 'LineWidth', style.lineWidth, 'YGrid', 'on', ...
    'GridAlpha', 0.12, 'FontName', style.font, 'FontSize', style.fontSize, 'XTickLabelRotation', 0);
if showXLabel, xlabel(ax, 'Buoyancy tendency (10^{-11} m s^{-3})', 'FontSize', style.fontSize); end
ylabel(ax, 'HAB / h_{BBL}', 'FontSize', style.fontSize);
% Mixing-sign brackets with their labels, outside the axes.
cmPerUnit = position(3) / diff(limits);
xBracket = limits(2) + 0.2 / cmPerUnit;
cap = 0.07 / cmPerUnit;
gap = 0.03 * diff(yLimits);
[bounds, bandLabels] = mixing_bands(P.heightNormalized, 1e11 * P.mixing, yLimits);
for b = 1:numel(bandLabels)
    y = bounds(b:b+1).' + [gap -gap];
    plot(ax, xBracket + [-cap 0 0 -cap], y([1 1 2 2]), '-', 'Color', colours(1, :), ...
        'LineWidth', style.bracketLineWidth, 'Clipping', 'off');
    text(ax, xBracket + 0.12 / cmPerUnit, mean(y), bandLabels{b}, 'FontName', style.font, ...
        'FontSize', style.fontSize, 'Color', colours(1, :), 'VerticalAlignment', 'middle', 'Clipping', 'off');
end
top = position(2) + position(4);
overlay = axes(fig, 'Units', 'centimeters', 'Position', [position(1), top + 0.03, position(3), 0.4], ...
    'Visible', 'off', 'XLim', [0 1], 'YLim', [0 1]);
text(overlay, 0.5, (style.titleRaise - 0.03) / 0.4, titleText, 'FontName', style.font, ...
    'FontSize', style.fontSize, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'baseline');
text(overlay, -style.panelLetterGap / position(3), (style.letterRaise - 0.03) / 0.4, letter, ...
    'FontName', style.font, 'FontSize', style.panelFontSize, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'baseline', 'Clipping', 'off');
end

function [bounds, labels] = mixing_bands(eta, mixing, yLimits)
% Height ranges of one sign of the mixing tendency between its zero
% crossings (linear between layer centres) and the axis limits; the usual
% +/-/+ profile is labelled near-bottom upwelling, downwelling and interior
% upwelling.
valid = isfinite(mixing(:)) & mixing(:) ~= 0;
eta = eta(valid);
mixing = mixing(valid);
change = find(sign(mixing(1:end-1)) ~= sign(mixing(2:end)));
crossings = eta(change) - mixing(change) .* (eta(change+1) - eta(change)) ./ (mixing(change+1) - mixing(change));
shown = crossings > yLimits(1) & crossings < yLimits(2);
change = change(shown);
bounds = [yLimits(1); crossings(shown); yLimits(2)];
signs = sign(mixing([1; change(:) + 1]));
signs(1) = signs(1) * (-1)^nnz(crossings <= yLimits(1));
labels = cell(1, numel(signs));
labels(signs > 0) = {'Upwelling'};
labels(signs < 0) = {'Downwelling'};
if isequal(signs(:).', [1 -1 1])
    labels = {{'Near-bottom', 'upwelling'}, 'Downwelling', {'Interior', 'upwelling'}};
end
end
