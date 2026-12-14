%% Figure 2: the idealized ridge simulations
% Reads data/Figure2_Ridge.mat and colormaps.mat, and writes
% figures/Figure2.png. All fields are averages over model years 16-20 unless
% noted; the 3D run is averaged along the ridge and over its two flanks.
%   (a)    The 3D run: instantaneous cyclonic relative vorticity, zeta*sgn(f),
%          of the surface boundary layer at sea level (14 July 2019 00:00),
%          the time-mean prograde velocity averaged over the bottom boundary
%          layer (BBL) on the seafloor, with arrows showing the direction of
%          the prograde flow, and the time-mean 1.5 C isotherm; relief
%          exaggerated 100-fold.
%   (b)    Eulerian-mean overturning streamfunction of the 2D run.
%   (c-e)  Eulerian-mean, eddy and residual overturning streamfunctions of the
%          3D run, against distance from the ridge crest and height above
%          bottom. Gray arrows mark each cell's sense of rotation; dash-dot,
%          the time-mean top of the BBL.
%   (f, g) Mixing tendency (colours) and isotherms of the 3D and 2D runs;
%          insets: the same field near the bed against height above bottom.
% The layout is set in an 18.3-cm frame and exported 17 cm wide, so text
% prints at 7 pt.

here = fileparts(mfilename('fullpath'));
S = load(fullfile(here, 'data', 'Figure2_Ridge.mat'));
colors = load(fullfile(here, 'colormaps.mat'));

figureSize = [18.3 16.3];
printWidth = 17;
k = figureSize(1) / printWidth;                % type and lines are set this much larger
L = struct('font', 'Arial', 'fontSize', 7 * k, 'panelFontSize', 8 * k, 'lineWidth', 0.5 * k, ...
    'rock', [0.80 0.80 0.78], 'figureSize', figureSize);
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 figureSize], 'Renderer', 'opengl');

%% (a) Overview of the 3D run
draw_overview(fig, S.overview, colors, L);
text_box(fig, [0.85 15.97 7.3 0.3], '3D eddying idealized ridge simulation', L.fontSize, 'center', L, 'bold');
text_box(fig, [0.15 15.97 0.6 0.3], 'a', L.panelFontSize, 'right', L, 'bold');
% Vertical colour bars with their headings, between (a) and (b).
draw_vertical_bar(fig, colors.balance256, 20, [-20 0 20], [10.2 14.0 0.18 1.2], ...
    {'Cyclonic relative', ['vorticity \zeta' char(183) 'sgn(f)'], '(10^{-5} s^{-1})'}, [15.3 0.9], L);
draw_vertical_bar(fig, colors.PuOr256, 15, [-15 0 15], [10.2 11.35 0.18 1.25], ...
    {'Prograde velocity', '(cm s^{-1})'}, [12.75 0.6], L);

%% (b)-(e) Overturning streamfunctions against height above bottom
O = S.overturning;
maps = {O.psi3DMean, O.psi3DEddy, O.psi3DResidual, O.psi2DMean};
letters = {'c', 'd', 'e', 'b'};
titles = {'3D mean, \Psi_{mean}', '3D eddy, \Psi_{eddy}', '3D residual, \Psi_{res}', ...
    {'2D simulation with 3D mean diffusivity', '2D mean, \Psi_{mean}'}};
boxes = [0.85 7.55 5.23 3.0; 6.68 7.55 5.23 3.0; 12.52 7.55 5.23 3.0; 12.52 12.25 5.23 3.0];
limits = [1 1 1 0.06];                          % m^2/s; colours saturate beyond
scales = [0.1 0.1 0.1 1e3];                     % asinh scale: colours linear below it (1e3: linear throughout)
bblHeights = {S.section3D, S.section3D, S.section3D, S.section2D};
mapAxes = gobjects(1, 4);
for m = 1:4
    ax = axes(fig, 'Units', 'centimeters', 'Position', boxes(m, :));
    hold(ax, 'on');
    [levels, palette] = band_levels(limits(m), scales(m), 41, maps{m}, colors.balance257);
    contourf(ax, O.xKm, O.heightAboveBottom, maps{m}.', levels, 'LineStyle', 'none');
    colormap(ax, palette);
    clim(ax, [-1 1] * limits(m));
    plot(ax, bblHeights{m}.xKm, bblHeights{m}.bblHeight, '-.', 'Color', [0.15 0.15 0.15], 'LineWidth', 0.7 * k);
    set(ax, 'XLim', [0 600], 'YLim', [0 300], 'XTick', 0:150:600, 'YTick', 0:100:300, ...
        'TickDir', 'out', 'Box', 'on', 'Layer', 'top', 'FontName', L.font, 'FontSize', L.fontSize, ...
        'LineWidth', L.lineWidth, 'LabelFontSizeMultiplier', 1, 'TitleFontSizeMultiplier', 1);
    if m == 1 || m == 4
        ylabel(ax, 'Height above bottom (m)');
    else
        ax.YTickLabel = {};
    end
    letter_and_title(ax, letters{m}, titles{m}, 0.07, L);
    mapAxes(m) = ax;
end
% Arrows: the sense of each cell (blue cells turn clockwise, red ones
% counter-clockwise), placed by hand in each map's units (km, m above bottom).
arrows = { ...
    'c', 'line', [ 45 250;  45 105], 1; ...    % mean: down on the upslope side,
    'c', 'line', [105  35; 450  35], 1; ...    %   downslope along the bed,
    'c', 'line', [510 105; 510 250], 1; ...    %   up on the downslope side
    'd', 'line', [ 45 105;  45 250], 1; ...    % eddy: the mirror image
    'd', 'line', [450  35; 105  35], 1; ...
    'd', 'line', [510 250; 510 105], 1; ...
    'e', 'arc', [150 35  50 20  250  -90], [0.46 1]; ...    % residual: the upslope near-bed cell
    'e', 'arc', [530 80  60 45  -50 -270], [0.25 1]; ...    %   the downslope cell, open toward 600 km
    'b', 'arc', [300 56 125 37  250  -90], [0.46 1]};       % 2D mean: its cell
draw_arrows(fig, mapAxes, letters, arrows, k, L);
% Colour bars: one for (c)-(e) below the row, (b)'s inside its map.
map_colorbar(fig, [0.85 6.4 16.9 0.14], limits(1), scales(1), [-1 -0.5 -0.2 -0.1 0 0.1 0.2 0.5 1], ...
    colors.balance257, L);
text_box(fig, [0.85 6.57 16.9 0.25], 'm^2 s^{-1}', L.fontSize, 'right', L);
map_colorbar(fig, [13.05 14.85 3.0 0.14], limits(4), scales(4), [-0.06 -0.03 0 0.03 0.06], ...
    colors.balance257, L);
text_box(fig, [16.2 14.75 1.2 0.25], 'm^2 s^{-1}', L.fontSize, 'left', L);
text_box(fig, [0.85 6.78 16.9 0.4], 'Distance from ridge crest (km)', L.fontSize, 'center', L);
text_box(fig, [12.52 11.48 5.23 0.4], 'Distance from ridge crest (km)', L.fontSize, 'center', L);

%% (f, g) Mixing tendency and stratification
sections = {S.section3D, S.section2D};
titles = {'Mixing tendency and stratification (3D run)', 'Mixing tendency and stratification (2D run)'};
boxes = [0.85 1.2 7.1 3.9; 9.55 1.2 7.1 3.9];
mixScale = 0.1;                                 % 10^-11 m s^-3: colours linear below it
mixColor = @(b) asinh(1e11 * b / mixScale);
mixLimits = asinh([-2 2] / mixScale);
for c = 1:2
    E = sections{c};
    box = boxes(c, :);
    ax = axes(fig, 'Units', 'centimeters', 'Position', box, 'FontName', L.font, 'FontSize', L.fontSize, ...
        'LineWidth', L.lineWidth, 'TickDir', 'out', 'Box', 'on', 'Layer', 'top', ...
        'LabelFontSizeMultiplier', 1, 'TitleFontSizeMultiplier', 1);
    hold(ax, 'on');
    X = repmat(E.xKm, 1, size(E.z, 2));
    pcolor(ax, X, E.z / 1000, mixColor(E.mixingTendency));
    shading(ax, 'interp');
    colormap(ax, colors.RdBu81);
    clim(ax, mixLimits);
    [C, ~] = contour(ax, X, E.z / 1000, E.temperature, [0.2 0.4 0.6 0.8 1 1.2], ...
        'LineColor', [0.32 0.32 0.32], 'LineWidth', 0.5 * k);
    fill(ax, [E.xKm(1); E.xKm; E.xKm(end)], [-5; E.zBed / 1000; -5], L.rock, 'EdgeColor', 'none');
    plot(ax, E.xKm, E.zBed / 1000, 'Color', [0.25 0.25 0.25], 'LineWidth', 0.6);
    plot(ax, E.xKm, (E.zBed + E.bblHeight) / 1000, '-.', 'Color', [0.15 0.15 0.15], 'LineWidth', 0.7 * k);
    set(ax, 'XLim', [0 600], 'YLim', [-5 -2.65], 'XTick', 0:150:600, 'YTick', [-5 -4 -3], ...
        'YTickLabel', {'5', '4', '3'});
    label_isotherms(ax, C, 480, L);
    if c == 1, ylabel(ax, 'Depth (km)'); else, ax.YTickLabel = {}; end
    letter_and_title(ax, char('e' + c), titles{c}, 0.15, L);
    % Inset: the same field against height above bottom, on the rock.
    inset = [box(1:2) + [0.14 0.10] .* box(3:4), [0.32 0.32] .* box(3:4)];
    backing = axes(fig, 'Units', 'centimeters', 'Visible', 'off', 'XLim', [0 1], 'YLim', [0 1], ...
        'Position', [inset(1) - 0.42, inset(2) - 0.23, inset(3) + 0.57, inset(4) + 0.28]);
    patch(backing, [0 1 1 0], [0 0 1 1], L.rock, 'EdgeColor', 'none');
    ai = axes(fig, 'Units', 'centimeters', 'Position', inset, 'FontName', L.font, 'FontSize', L.fontSize, ...
        'LineWidth', L.lineWidth, 'TickDir', 'out', 'Box', 'on', 'Layer', 'top', 'LabelFontSizeMultiplier', 1);
    hold(ai, 'on');
    pcolor(ai, X, E.heightAboveBottom, mixColor(E.mixingTendency));
    shading(ai, 'interp');
    colormap(ai, colors.RdBu81);
    clim(ai, mixLimits);
    plot(ai, E.xKm, E.bblHeight, '-.', 'Color', [0.15 0.15 0.15], 'LineWidth', 0.7 * k);
    set(ai, 'XLim', [0 600], 'YLim', [0 200], 'XTick', [0 300 600], 'YTick', [0 100 200], 'XTickLabelRotation', 0);
    ylabel(ai, 'HAB (m)', 'BackgroundColor', L.rock, 'Margin', 0.1);
    text(ai, inset(3) / 2, inset(4) + 0.05, 'HAB zoom-in', 'Units', 'centimeters', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontName', L.font, ...
        'FontSize', L.fontSize, 'Color', ai.YColor, 'Clipping', 'off');
    if c == 2, mixingAxes = ax; end
end
mixBar = colorbar(mixingAxes, 'eastoutside', 'Units', 'centimeters', 'Position', [16.85 1.2 0.18 3.9]);
ticks = [-2 -0.5 -0.1 0 0.1 0.5 2];
set(mixBar, 'FontName', L.font, 'FontSize', L.fontSize, 'LineWidth', L.lineWidth, 'TickDirection', 'out', ...
    'Ticks', asinh(ticks / mixScale), 'TickLabels', compose('%g', ticks));
set(mixBar.Label, 'String', '10^{-11} m s^{-3}', 'FontName', L.font, 'FontSize', L.fontSize);
mixingAxes.Position = boxes(2, :);              % the colour bar can shrink its axes
text_box(fig, [0.85 0.38 16.9 0.35], 'Distance from ridge crest (km)', L.fontSize, 'center', L);

unicode_minus(fig);
outDir = fullfile(here, 'figures');
if ~isfolder(outDir), mkdir(outDir); end
try                                            % 17 cm wide, as printed (MATLAB R2025a and later)
    exportgraphics(fig, fullfile(outDir, 'Figure2.png'), 'Resolution', 600, 'BackgroundColor', 'white', ...
        'Units', 'centimeters', 'Padding', 0.12, 'Width', printWidth, 'PreserveAspectRatio', 'on');
catch                                          % earlier releases: the same figure at its 18.3-cm layout width
    exportgraphics(fig, fullfile(outDir, 'Figure2.png'), 'Resolution', 600, 'BackgroundColor', 'white');
end
fprintf('Saved %s\n', fullfile(outDir, 'Figure2.png'));

%% Local functions
function draw_overview(fig, O, colors, L)
% The 3D run in perspective: the vorticity map at sea level, the seafloor
% coloured by the BBL prograde velocity over rock walls, with an arrow on
% each flank, and the 1.5 C isotherm, with the domain's dimensions and a
% depth scale.
exaggeration = 100;                            % plotted km per km of depth, divided by 1000 below
toZ = @(depthM) -depthM / 1000 * exaggeration;
outline = [0.25 0.25 0.25];
ax = axes(fig, 'Units', 'centimeters', 'Position', [0.3 10.95 8.9 5.05]);
hold(ax, 'on');
xe = O.xEdgesKm; ye = O.yEdgesKm.';
bed = griddedInterpolant({O.xKm, O.yKm}, O.bottomDepth, 'linear', 'linear');
[XB, YB] = ndgrid(xe, ye);
ZB = toZ(bed(XB, YB));
% Rock walls down to 5.2 km below the seafloor's edges.
base = toZ(5200);
edgeX = {XB(:, 1), XB(end, :).', flipud(XB(:, end)), fliplr(XB(1, :)).'};
edgeY = {YB(:, 1), YB(end, :).', flipud(YB(:, end)), fliplr(YB(1, :)).'};
edgeZ = {ZB(:, 1), ZB(end, :).', flipud(ZB(:, end)), fliplr(ZB(1, :)).'};
for side = 1:4
    patch(ax, [edgeX{side}; edgeX{side}(end); edgeX{side}(1)], [edgeY{side}; edgeY{side}(end); edgeY{side}(1)], ...
        [edgeZ{side}; base; base], L.rock, 'EdgeColor', 'none', 'FaceLighting', 'none');
end
plot3(ax, xe([1 end end 1 1]), ye([1 1 end end 1]), base * ones(1, 5), 'Color', outline, 'LineWidth', 0.7 * L.lineWidth);
% Seafloor (transposed so the normals point up) and the sea-level map.
surface(ax, XB.', YB.', ZB.', 'CData', permute(rgb_image(100 * O.progradeVelocity, colors.PuOr256, 15), [2 1 3]), ...
    'FaceColor', 'texturemap', 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.45, ...
    'DiffuseStrength', 0.55, 'SpecularStrength', 0, 'BackFaceLighting', 'unlit');
[XS, YS] = ndgrid(xe, ye);
surface(ax, XS.', YS.', zeros(size(XS.')), 'CData', permute(rgb_image(1e5 * O.vorticity, colors.balance256, 20), [2 1 3]), ...
    'FaceColor', 'texturemap', 'EdgeColor', 'none', 'FaceLighting', 'none');
% The isotherm: a translucent surface, its edges, and its traces on the
% front (y = 0) and back (y = 1000 km) faces.
isoColor = [0.06 0.42 0.49];
V = double(O.isothermVertices); V(:, 3) = toZ(-V(:, 3));
F = double(O.isothermFaces);
patch(ax, 'Faces', F, 'Vertices', V, 'FaceColor', isoColor, 'FaceAlpha', 0.14, 'EdgeColor', 'none', ...
    'FaceLighting', 'gouraud', 'AmbientStrength', 0.65, 'DiffuseStrength', 0.35, 'SpecularStrength', 0, ...
    'BackFaceLighting', 'reverselit');
E = freeBoundary(triangulation(F, V));
plot_segments(ax, V(E(:, 1), :), V(E(:, 2), :), isoColor, 0.8 * L.lineWidth);
faceY = [0 1000]; widths = [0.8 0.4];
allEdges = [F(:, [1 2]); F(:, [2 3]); F(:, [3 1])];
for side = 1:2
    on = abs(V(:, 2) - faceY(side)) < 1e-6;
    edges = allEdges(all(on(allEdges), 2), :);
    plot_segments(ax, V(edges(:, 1), :), V(edges(:, 2), :), isoColor, widths(side));
end
plot3(ax, xe, zeros(size(xe)), toZ(bed(xe, zeros(size(xe)))), 'Color', outline, 'LineWidth', 0.7);   % bed at y = 0
% Arrows on the seafloor, 300 km from the crest, pointing the way of the
% prograde flow on each flank: [x, y from, y to] in km.
for arrow = [-300 70 270; 300 290 90].'
    seafloor_arrow(ax, bed, toZ, arrow);
end
plot3(ax, [XB(:, 1); XB(end, :).'; flipud(XB(:, end)); fliplr(XB(1, :)).'], ...
    [YB(:, 1); YB(end, :).'; flipud(YB(:, end)); fliplr(YB(1, :)).'], ...
    [ZB(:, 1); ZB(end, :).'; flipud(ZB(:, end)); fliplr(ZB(1, :)).'] + 1, 'Color', outline, 'LineWidth', L.lineWidth);
plot3(ax, xe([1 end end 1 1]), ye([1 1 end end 1]), zeros(1, 5), 'Color', outline, 'LineWidth', L.lineWidth);
% Light and camera (perspective, pulled in to 3 scene diagonals).
light(ax, 'Style', 'infinite', 'Position', [-0.6 0.8 1]);
light(ax, 'Style', 'infinite', 'Position', [0.6 -0.8 0.6], 'Color', 0.5 * [1 1 1]);
viewAngles = [-5 30];
daspect(ax, [1 1 1]);
view(ax, viewAngles);
camproj(ax, 'perspective');
axis(ax, 'off');
ax.SortMethod = 'depth';
ax.Clipping = 'off';
pad = 100;
xlim(ax, [xe(1) - pad, xe(end) + 0.25 * pad]);
ylim(ax, [ye(1) - 1.7 * pad, ye(end) + 0.15 * pad]);
zlim(ax, [toZ(5650) - 35, 50]);
diagonal = norm([diff(xlim(ax)) diff(ylim(ax)) diff(zlim(ax))]);
direction = [sind(viewAngles(1)) * cosd(viewAngles(2)), -cosd(viewAngles(1)) * cosd(viewAngles(2)), sind(viewAngles(2))];
ax.CameraPosition = ax.CameraTarget + 3 * diagonal * direction;
% Dashed posts from the sea-level corners to the seafloor, but not at the
% corner nearest the camera.
cx = xe([1 end end 1]); cy = ye([1 1 end end]); cz = [ZB(1, 1) ZB(end, 1) ZB(end, end) ZB(1, end)];
[~, nearest] = min(sum(([cx(:) cy(:) cz(:)] - ax.CameraPosition).^2, 2));
for c = setdiff(1:4, nearest)
    plot3(ax, cx([c c]), cy([c c]), [cz(c) 0], '--', 'Color', [0.55 0.55 0.55], 'LineWidth', 0.8 * L.lineWidth);
end
% Dimensions: 2000 km across the ridge (behind the domain), 1000 km along it.
spanStyle = {'Color', outline, 'LineWidth', 0.7 * L.lineWidth};
textStyle = {'FontName', L.font, 'FontSize', L.fontSize, 'Color', outline, 'Clipping', 'off'};
y = ye(end) + 0.5 * pad;
plot3(ax, xe([1 end]), [y y], [1 1], spanStyle{:});
for x = xe([1 end]).', plot3(ax, [x x], y + [-0.2 0.2] * pad, [1 1], spanStyle{:}); end
text(ax, mean(xe([1 end])), ye(end) + 0.8 * pad, 1, sprintf('%g km', diff(xe([1 end]))), textStyle{:}, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
x = xe(1) - pad;
plot3(ax, [x x], ye([1 end]), [1 1], spanStyle{:});
for y = ye([1 end]), plot3(ax, x + [-0.2 0.2] * pad, [y y], [1 1], spanStyle{:}); end
text(ax, xe(1) - 2 * pad, mean(ye([1 end])), 1, sprintf('%g km', diff(ye([1 end]))), textStyle{:}, ...
    'Rotation', 90, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
% Depth scale (km) at the front left corner.
x = xe(1) - 0.45 * pad;
ticks = [0 2 5];
plot3(ax, [x x], [0 0], toZ(1000 * ticks([1 end])), 'Color', outline, 'LineWidth', L.lineWidth);
for t = ticks
    alignment = 'middle'; if t == 0, alignment = 'top'; end
    text(ax, x - 0.1 * pad, 0, toZ(1000 * t), sprintf('%g', t), textStyle{:}, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', alignment);
end
text(ax, x - 1.6 * pad, 0, mean(toZ(1000 * ticks([1 end]))), 'Depth (km)', textStyle{:}, ...
    'Rotation', 90, 'HorizontalAlignment', 'center');
% The crest to mid-slope distance, 300 km, below the rock.
z = toZ(5650); y = -55;
plot3(ax, [0 300], [y y], [z z], 'Color', outline, 'LineWidth', L.lineWidth);
for x = [0 300]
    plot3(ax, [x x], [0 y], [toZ(bed(x, 0)) z], ':', 'Color', [0.55 0.55 0.55], 'LineWidth', 0.8 * L.lineWidth);
    plot3(ax, [x x], y + [-16 16], [z z], 'Color', outline, 'LineWidth', L.lineWidth);
end
text(ax, 150, y, z - 10, '300 km', textStyle{:}, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'top', 'Rotation', screen_angle(ax, [150 y z - 10]));
% The isotherm's label, on its surface over the left flank.
point = [-570 145];
[~, nearestVertex] = min(sum((V(:, 1:2) - point).^2, 2));
anchor = [point V(nearestVertex, 3) + 1];
text(ax, anchor(1), anchor(2), anchor(3), ['Mean 1.5' char(176) 'C isotherm'], 'FontName', L.font, ...
    'FontSize', L.fontSize, 'Color', isoColor, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
    'Rotation', screen_angle(ax, anchor), 'Clipping', 'off');
end

function rgb = rgb_image(field, cmap, limit)
% Colour image of a field over [-limit, limit] (saturating); NaN light grey.
n = size(cmap, 1);
index = 1 + round((max(-limit, min(limit, field)) + limit) / (2 * limit) * (n - 1));
valid = isfinite(field);
index(~valid) = 1;
rgb = reshape(cmap(index(:), :), [size(field) 3]);
for c = 1:3
    channel = rgb(:, :, c);
    channel(~valid) = 0.93;
    rgb(:, :, c) = channel;
end
end

function seafloor_arrow(ax, bed, toZ, row)
% A flat dark arrow with a white edge lying on the seafloor along y, at
% x = row(1) from y = row(2) to y = row(3) (km). The ridge is uniform along
% y, so the arrow keeps its depth along its length; across its width it
% follows the bed, lifted 4 plotted km to stay in front of it. The fill is
% unlit, so its colour does not change with the slope's lighting.
x0 = row(1); y0 = row(2); y1 = row(3); s = sign(y1 - y0);
w = 20 / 2; W = 56 / 2;                        % half widths of the shaft and head (km)
yHead = y1 - s * min(70, 0.8 * abs(y1 - y0));  % head 70 km long
xy = [x0 - w y0; x0 + w y0; x0 + w yHead; x0 + W yHead; x0 y1; x0 - W yHead; x0 - w yHead];
lifted = @(p) toZ(bed(p(:, 1), p(:, 2))) + 4;
% Points inside the outline let the facets follow the bed's curvature.
[gx, gy] = ndgrid(x0 + linspace(-W, W, 9), unique([linspace(y0, yHead, 6) linspace(yHead, y1, 6)]));
[inside, onEdge] = inpolygon(gx(:), gy(:), xy(:, 1), xy(:, 2));
inside = inside & ~onEdge;
points = unique([xy; gx(inside) gy(inside)], 'rows', 'stable');
T = delaunayTriangulation(points, [(1:7).' [2:7 1].']);   % the outline as constrained edges
patch(ax, 'Faces', T.ConnectivityList(isInterior(T), :), 'Vertices', [T.Points lifted(T.Points)], ...
    'FaceColor', [0.1 0.1 0.1], 'EdgeColor', 'none', 'FaceLighting', 'none');
edge = [xy; xy(1, :)];
edge = interp1(1:size(edge, 1), edge, linspace(1, size(edge, 1), 8 * size(edge, 1)));
plot3(ax, edge(:, 1), edge(:, 2), lifted(edge) + 0.5, 'Color', 'w', 'LineWidth', 0.5);
end

function plot_segments(ax, p, q, color, width)
% Line segments from the rows of p to the rows of q, as one line object.
xyz = nan(3 * size(p, 1), 3);
xyz(1:3:end, :) = p;
xyz(2:3:end, :) = q;
plot3(ax, xyz(:, 1), xyz(:, 2), xyz(:, 3), 'Color', color, 'LineWidth', width);
end

function angle = screen_angle(ax, point)
% On-screen angle of the x direction at point, for text that runs along it.
forward = ax.CameraTarget - ax.CameraPosition;
forward = forward / norm(forward);
right = cross(forward, ax.CameraUpVector); right = right / norm(right);
up = cross(right, forward);
d = [point; point + [1 0 0]] - ax.CameraPosition;
uv = [d * right.', d * up.'] ./ (d * forward.');
delta = diff(uv, 1, 1);
angle = atan2d(delta(2), delta(1));
if angle > 90, angle = angle - 180; elseif angle < -90, angle = angle + 180; end
end

function draw_vertical_bar(fig, cmap, limit, ticks, box, heading, headingBox, L)
% A vertical colour bar at box (cm) with its heading centred over it, the
% text hanging from the top of a 3-cm box at headingBox = [bottom height].
carrier = axes(fig, 'Units', 'centimeters', 'Position', [0.01 0.01 0.01 0.01], 'Visible', 'off', 'CLim', [-limit limit]);
colormap(carrier, cmap);
colorBar = colorbar(carrier, 'eastoutside');
set(colorBar, 'Units', 'centimeters', 'Position', box, 'FontName', L.font, 'FontSize', L.fontSize, ...
    'LineWidth', L.lineWidth, 'TickDirection', 'out', 'AxisLocation', 'out', 'Ticks', ticks);
position = [box(1) + (box(3) - 3.0) / 2, headingBox(1), 3.0, headingBox(2)];
annotation(fig, 'textbox', position ./ [L.figureSize L.figureSize], 'String', heading, ...
    'FontName', L.font, 'FontSize', L.fontSize, 'EdgeColor', 'none', 'Margin', 0, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FitBoxToText', 'off');
end

function [levels, palette] = band_levels(limit, scale, count, values, base)
% Filled-contour levels of a streamfunction: count bands between -limit and
% limit, spaced evenly in asinh(value/scale), each coloured by the colour
% map at its centre (in asinh space) and the band around zero white. The
% palette, sampled finely over [-limit, limit], gives every band its colour
% (contourf colours a band by its lower level). Values beyond the limits
% fill the end bands.
edges = scale * sinh(linspace(asinh(-limit / scale), asinh(limit / scale), count + 1));
edges([1 end]) = [-limit limit];
centres = (edges(1:end-1) + edges(2:end)) / 2;
fraction = (asinh(centres / scale) - asinh(-limit / scale)) / (2 * asinh(limit / scale));
bandColors = interp1(linspace(0, 1, size(base, 1)), base, fraction);
bandColors(edges(1:end-1) <= 0 & edges(2:end) >= 0, :) = 1;
samples = 8192;
x = -limit + (0:samples - 1) / samples * 2 * limit;
palette = bandColors(discretize(x, edges), :);
for band = 2:count                              % both palette entries next to each level take the new band
    position = (edges(band) + limit) / (2 * limit) * samples;
    index = min(max(unique([floor(position) + 1, ceil(position) + 1, round(position)]), 1), samples);
    palette(index, :) = repmat(bandColors(band, :), numel(index), 1);
end
levels = edges;
finite = values(isfinite(values));
if min(finite) < levels(1), levels = [min(finite) levels]; end
if max(finite) > levels(end), levels = [levels max(finite)]; end
end

function map_colorbar(fig, box, limit, scale, ticks, base, L)
% A horizontal colour bar of the bands of band_levels, evenly spaced in
% asinh(value/scale), with ticks at the listed values.
count = 41;
edges = scale * sinh(linspace(asinh(-limit / scale), asinh(limit / scale), count + 1));
centres = (edges(1:end-1) + edges(2:end)) / 2;
fraction = (asinh(centres / scale) - asinh(-limit / scale)) / (2 * asinh(limit / scale));
bandColors = interp1(linspace(0, 1, size(base, 1)), base, fraction);
bandColors(edges(1:end-1) <= 0 & edges(2:end) >= 0, :) = 1;
carrier = axes(fig, 'Units', 'centimeters', 'Position', [box(1) box(2) + box(4) + 0.2 box(3) 0.01], ...
    'Visible', 'off', 'CLim', asinh([-limit limit] / scale));
colormap(carrier, repelem(bandColors, 16, 1));
colorBar = colorbar(carrier, 'southoutside');
set(colorBar, 'Units', 'centimeters', 'Position', box, 'FontName', L.font, 'FontSize', L.fontSize, ...
    'LineWidth', L.lineWidth, 'TickDirection', 'out', 'AxisLocation', 'out', ...
    'Ticks', asinh(ticks / scale), 'TickLabels', compose('%g', ticks));
colorBar.Ruler.TickLabelRotation = 0;          % labels level on the short bar of (b)
end

function draw_arrows(fig, mapAxes, letters, arrows, k, L)
% Arrows in page centimetres over the maps: a white outline (halo) under
% each, then the line and a triangular head at each listed fraction of
% its length.
color = [0.28 0.28 0.28]; width = 1.0 * k; haloWidth = 1.8 * k;   % points
headLength = 0.2; headHalfWidth = 0.075;      % cm
page = L.figureSize;
overlay = axes(fig, 'Units', 'centimeters', 'Position', [0 0 page], 'XLim', [0 page(1)], ...
    'YLim', [0 page(2)], 'Visible', 'off', 'HitTest', 'off');
hold(overlay, 'on');
for m = 1:numel(letters)
    rows = find(strcmp(arrows(:, 1), letters{m})).';
    ax = mapAxes(m); box = ax.Position;
    toCm = @(x, y) [box(1) + (x(:) - ax.XLim(1)) / diff(ax.XLim) * box(3), ...
        box(2) + (y(:) - ax.YLim(1)) / diff(ax.YLim) * box(4)];
    drawn = struct('path', {}, 'heads', {});
    for r = rows
        geometry = arrows{r, 3};
        if strcmp(arrows{r, 2}, 'line')
            xy = toCm(geometry(:, 1), geometry(:, 2));
        else                                     % [xCentre yCentre xRadius yRadius fromDeg toDeg]
            t = linspace(geometry(5), geometry(6), ceil(abs(geometry(6) - geometry(5)) / 2) + 1).';
            xy = toCm(geometry(1) + geometry(3) * cosd(t), geometry(2) + geometry(4) * sind(t));
        end
        along = [0; cumsum(sqrt(sum(diff(xy).^2, 2)))];
        at = @(d) [interp1(along, xy(:, 1), d), interp1(along, xy(:, 2), d)];
        heads = {};
        path = xy;
        for f = arrows{r, 4}
            tip = at(f * along(end));
            back = at(f * along(end) - headLength);
            u = (tip - back) / norm(tip - back); n = [-u(2) u(1)];
            heads{end + 1} = [tip; back + n * headHalfWidth; back - n * headHalfWidth]; %#ok<AGROW>
            if f == 1                            % the line stops inside the end head
                path = [xy(along < along(end) - headLength / 2, :); at(along(end) - headLength / 2)];
            end
        end
        drawn(end + 1) = struct('path', path, 'heads', {heads}); %#ok<AGROW>
    end
    for a = drawn                                % halos first, under all of the map's arrows
        start = a.path(1, :) - (a.path(2, :) - a.path(1, :)) / norm(a.path(2, :) - a.path(1, :)) * (haloWidth - width) / 2 * 2.54 / 72;
        plot(overlay, [start(1); a.path(:, 1)], [start(2); a.path(:, 2)], 'Color', 'w', 'LineWidth', haloWidth);
        for h = a.heads
            patch(overlay, h{1}(:, 1), h{1}(:, 2), 'w', 'EdgeColor', 'w', 'LineWidth', haloWidth - width, 'LineJoin', 'round');
        end
    end
    for a = drawn
        plot(overlay, a.path(:, 1), a.path(:, 2), 'Color', color, 'LineWidth', width);
        for h = a.heads
            patch(overlay, h{1}(:, 1), h{1}(:, 2), color, 'EdgeColor', 'none');
        end
    end
end
end

function letter_and_title(ax, letter, title_, raise, L)
% Title centred over the axes, its last row raise cm above them (earlier
% rows 0.68 cm apart); the bold letter alone at the left, 0.1 cm from the
% axes, 0.2 cm above them or on the first row's baseline.
ax.Units = 'centimeters';
rows = cellstr(title_);
n = numel(rows);
top = ax.Position(4);
for r = 1:n
    text(ax, ax.Position(3) / 2, top + raise + (n - r) * 0.68, rows{r}, 'Units', 'centimeters', ...
        'FontName', L.font, 'FontSize', L.fontSize, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'baseline', 'Clipping', 'off');
end
letterY = top + 0.2;
if n > 1, letterY = top + raise + (n - 1) * 0.68; end
text(ax, -0.1, letterY, letter, 'Units', 'centimeters', 'FontName', L.font, 'FontSize', L.panelFontSize, ...
    'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'baseline', 'Clipping', 'off');
end

function label_isotherms(ax, C, targetX, L)
% One label per isotherm, where its line passes nearest x = targetX inside
% the axes, along the line; 1.2 C carries the unit.
xRange = diff(ax.XLim); yRange = diff(ax.YLim);
for level = [0.2 0.4 0.6 0.8 1 1.2]
    cursor = 1; best = Inf; point = []; angle = 0;
    while cursor < size(C, 2)
        count = C(2, cursor); v = C(:, cursor + (1:count));
        if C(1, cursor) == level
            inside = find(v(1, :) >= ax.XLim(1) & v(1, :) <= ax.XLim(2) & v(2, :) >= ax.YLim(1) & v(2, :) <= ax.YLim(2));
            padded = inside(v(1, inside) > ax.XLim(1) + 0.06 * xRange & v(1, inside) < ax.XLim(2) - 0.06 * xRange);
            if ~isempty(padded), inside = padded; end   % room for the whole label
            if ~isempty(inside)
                [distance, j] = min(abs(v(1, inside) - targetX)); i = inside(j);
                if distance < best
                    best = distance; point = v(:, i);
                    tangent = v(:, min(count, i + 1)) - v(:, max(1, i - 1));
                    angle = atan2d(tangent(2) / yRange * ax.Position(4), tangent(1) / xRange * ax.Position(3));
                    if angle > 90, angle = angle - 180; elseif angle < -90, angle = angle + 180; end
                end
            end
        end
        cursor = cursor + count + 1;
    end
    if isempty(point), continue, end
    alignment = 'middle';                      % near the top or bottom edge, the label stays inside
    if point(2) > ax.YLim(2) - 0.04 * yRange, alignment = 'top'; angle = 0;
    elseif point(2) < ax.YLim(1) + 0.04 * yRange, alignment = 'bottom'; angle = 0;
    end
    label = sprintf('%g', level);
    if level == 1.2, label = [label char(176) 'C']; end
    text(ax, point(1), point(2), label, 'FontName', L.font, 'FontSize', L.fontSize, 'Color', [0.32 0.32 0.32], ...
        'Rotation', angle, 'HorizontalAlignment', 'center', 'VerticalAlignment', alignment, ...
        'BackgroundColor', 'w', 'Margin', 0.5, 'Clipping', 'on', 'Interpreter', 'none');
end
end

function text_box(fig, box, value, fontSize, alignment, L, weight)
% Text in a box given in cm on the page.
if nargin < 7, weight = 'normal'; end
annotation(fig, 'textbox', box ./ [L.figureSize L.figureSize], 'String', value, 'Interpreter', 'tex', ...
    'FontName', L.font, 'FontSize', fontSize, 'FontWeight', weight, 'EdgeColor', 'none', 'Margin', 0, ...
    'HorizontalAlignment', alignment, 'VerticalAlignment', 'middle');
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
