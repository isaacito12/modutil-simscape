function fig = plotTimedProfile(NameValuePair)
% plotTimedProfile  Plot a speed profile over position, v(x), and over time, v(t).
%
%   mus2.sim.SpeedProfile.plotTimedProfile(HorizontalPosition=x, SpeedProfile=v) computes the
%   profile over time with buildZoneData (see getTimedProfile for the options) and plots:
%   - v(x): the refined profile, the specified points, and the zone boundaries.
%   - v(t): the refined profile, the specified points at their times, and the stops between
%     zones (shaded).
%
%   You can run this function without any arguments. It then plots a default profile with
%   two zones.
%
%   To plot data that is already computed, use DataSource="zonedata" with ZoneData, the
%   output of buildZoneData. The other data options are then ignored.
%
%   Plot selects "Both" (default, a new figure with v(x) above v(t)), "Position" (v(x)), or
%   "Time" (v(t)). With ParentAxes, the plot is drawn into the given axes, and Plot must be
%   "Position" or "Time". Theme and ThemeMode are used only if ParentAxes is not specified.
%
%   The graphics objects have the tags "RefinedProfile", "SpecifiedPoints", "ZoneBoundary",
%   and "Stop", so that they can be found with findobj.
%
%   See also mus2.sim.SpeedProfile.getTimedProfile, mus2.sim.SpeedProfile.buildZoneData

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.ParentAxes matlab.graphics.axis.Axes {mustBeScalarOrEmpty}

  % These are valid only when ParentAxes is not specified.
  NameValuePair.Theme {mustBeMember(NameValuePair.Theme, ["light", "dark"])} = "light"
  NameValuePair.ThemeMode {mustBeMember(NameValuePair.ThemeMode, ["auto", "manual"])} = "auto"

  NameValuePair.Plot (1,1) string {mustBeMember(NameValuePair.Plot, ["Both", "Position", "Time"])} = "Both"

  % ZoneData is used only if DataSource is "zonedata".
  NameValuePair.DataSource (1,1) string {mustBeMember(NameValuePair.DataSource, ["direct", "zonedata"])} = "direct"
  NameValuePair.ZoneData (1,:) struct

  % ===========================================================================
  % Options for the direct data source (see getTimedProfile)

  NameValuePair.HorizontalPosition (1,:) double {mus2.CodeUtil.mustBeStrictAscend} = [0 1 3 4 5 7 8]
  NameValuePair.SpeedProfile (1,:) double = [0 2 2 0 3 3 0]
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6
  NameValuePair.MaxStep (1,1) double {mustBePositive} = 1/4
  NameValuePair.ZoneTiming (1,1) string {mustBeMember(NameValuePair.ZoneTiming, ["StopDuration" "ZoneStartTime"])} = "StopDuration"

  % No default values, so that only the specified ones are passed to buildZoneData.
  NameValuePair.StopDuration (1,:) double {mustBeNonnegative}
  NameValuePair.ZoneStartTime (1,:) double {mustBeNonnegative}
end  % arguments

arguments (Output)
  % Return a figure object so that functions like exportgraphics can work with the plot.
  fig matlab.ui.Figure {mustBeScalarOrEmpty}
end  % arguments

errorID = "plotTimedProfile:";

% -----------------------------------------------------------------------------
% Collect the zone data from the specified data source.

if NameValuePair.DataSource == "direct"
  data_options = struct( ...
    HorizontalPosition = NameValuePair.HorizontalPosition, ...
    SpeedProfile = NameValuePair.SpeedProfile, ...
    ZeroSpeedThreshold = NameValuePair.ZeroSpeedThreshold, ...
    MaxStep = NameValuePair.MaxStep, ...
    ZoneTiming = NameValuePair.ZoneTiming );
  for option = ["StopDuration" "ZoneStartTime"]
    if isfield(NameValuePair, option)
      data_options.(option) = NameValuePair.(option);
    end  % if
  end  % for

  name_value_cell = namedargs2cell(data_options);
  zone_data = mus2.sim.SpeedProfile.buildZoneData(name_value_cell{:});

else
  % NameValuePair.DataSource == "zonedata"

  if not(isfield(NameValuePair, "ZoneData"))
    id = errorID + "MissingZoneData";
    msg = mus2.CodeUtil.i18n("ZoneData must be specified if DataSource is ""zonedata"".");

    throw(MException(id, msg))

  end  % if
  zone_data = NameValuePair.ZoneData;

end  % if

% -----------------------------------------------------------------------------
% Target axes

if isfield(NameValuePair, "ParentAxes")
  if NameValuePair.Plot == "Both"
    id = errorID + "ParentAxesNeedsSinglePlot";
    msg = mus2.CodeUtil.i18n("Plot must be ""Position"" or ""Time"" if ParentAxes is specified.");

    throw(MException(id, msg))

  end  % if

  % NameValuePair.ParentAxes is guaranteed to be of type matlab.graphics.axis.Axes.
  % Its parent can be a layout, so the figure is found with ancestor.
  target_axes = NameValuePair.ParentAxes;
  target_fig = ancestor(target_axes, "figure");
  plot_types = NameValuePair.Plot;

else
  target_fig = figure(WindowStyle="normal");
  target_fig.ThemeMode = NameValuePair.ThemeMode;
  target_fig.Theme = NameValuePair.Theme;

  if NameValuePair.Plot == "Both"
    tiled_layout = tiledlayout(target_fig, 2, 1, TileSpacing="compact");
    target_axes = [nexttile(tiled_layout), nexttile(tiled_layout)];
    plot_types = ["Position" "Time"];
  else
    target_axes = axes(target_fig);
    plot_types = NameValuePair.Plot;
  end  % if

end  % if

% -----------------------------------------------------------------------------
% The spliced table, as getTimedProfile returns it, and the specified points of all zones.

timed_profile = mus2.sim.SpeedProfile.spliceZones(zone_data(:).Table1);

specified_points = vertcat(zone_data(:).Table3);

for plot_k = 1 : numel(plot_types)
  ax = target_axes(plot_k);

  cla(ax)
  hold(ax, "on")

  if plot_types(plot_k) == "Position"
    plotOverPosition(ax, zone_data, timed_profile, specified_points)
  else
    plotOverTime(ax, zone_data, timed_profile, specified_points)
  end  % if

  ylabel(ax, "Speed, $v$", Interpreter="latex")
  axis(ax, "padded")
  grid(ax, "on")
  hold(ax, "off")
end  % for

if nargout > 0
  fig = target_fig;
end  % if
end  % function

function plotOverPosition(ax, zone_data, timed_profile, specified_points)
% v(x): refined profile, specified points, and the boundaries between zones.

refined_line = plot(ax, timed_profile.XRefined, timed_profile.VRefined, "-", ...
  LineWidth=1.2, Tag="RefinedProfile");

specified_marker = scatter(ax, specified_points.X, specified_points.V, 60, "o", ...
  LineWidth=1.2, Tag="SpecifiedPoints");

% The zones meet where the previous zone ends.
for zone_k = 1 : numel(zone_data) - 1
  xline(ax, zone_data(zone_k).Table1.XRefined(end), ":", Tag="ZoneBoundary", LineWidth=1.4);
end  % for

% Specify the curves for the legend, so that the boundary lines are not included.
% The legend is below the axes, so that it never hides the curves.
legend(ax, [refined_line, specified_marker], ...
  [mus2.CodeUtil.i18n("Refined profile"), mus2.CodeUtil.i18n("Specified points")], ...
  Location="southoutside", Orientation="horizontal")

title(ax, "Speed over position, $v(x)$", Interpreter="latex")
xlabel(ax, "Horizontal position, $x$", Interpreter="latex")

end  % function

function plotOverTime(ax, zone_data, timed_profile, specified_points)
% v(t): refined profile, specified points at their times, and the stops between zones.

% A stop is the time from the end of a zone to the start of the next zone.
% Back-to-back zones have no stop.
num_joints = numel(zone_data) - 1;
t_end = arrayfun(@(k) zone_data(k).Table1.TDerived(end), 1 : num_joints);
t_start = arrayfun(@(k) zone_data(k + 1).Table1.TDerived(1), 1 : num_joints);
is_stop = t_start > t_end;
if any(is_stop)
  stop_shade = xregion(ax, t_end(is_stop), t_start(is_stop), Tag="Stop");
  set(stop_shade, EdgeColor="none", FaceColor="#888", FaceAlpha=0.3)
end  % if

refined_line = plot(ax, timed_profile.TDerived, timed_profile.VRefined, "-", ...
  LineWidth=1.2, Tag="RefinedProfile");

specified_marker = scatter(ax, specified_points.TIdentified, specified_points.V, 60, "o", ...
  LineWidth=1.2, Tag="SpecifiedPoints");

% Specify the curves for the legend: one entry for all the stops.
curves = [refined_line, specified_marker];
legend_text = [mus2.CodeUtil.i18n("Refined profile"), mus2.CodeUtil.i18n("Specified points")];
if any(is_stop)
  curves = [curves, stop_shade(1)];
  legend_text = [legend_text, mus2.CodeUtil.i18n("Stop")];
end  % if
% The legend is below the axes, so that it never hides the curves.
legend(ax, curves, legend_text, Location="southoutside", Orientation="horizontal")

title(ax, "Speed over time, $v(t)$", Interpreter="latex")
xlabel(ax, "Time, $t$", Interpreter="latex")

end  % function
