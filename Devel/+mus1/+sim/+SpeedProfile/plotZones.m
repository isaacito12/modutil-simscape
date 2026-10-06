function fig = plotZones(NameValuePair)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.ZonedData struct

  NameValuePair.ZoneTitleMode string {mustBeMember(NameValuePair.ZoneTitleMode, ["auto", "specify", "off"])} = "auto"

  % ZoneTitleText is used only if ZoneTitleMode is "specify". (Ignored if ZoneTitleMode is "auto" or "off".)
  NameValuePair.ZoneTitleText (1,1) string = ""
end  % arguments

arguments (Output)
  % Return a figure object so that functions like exportgraphics can work with the plot.
  fig matlab.ui.Figure {mustBeScalarOrEmpty}
end  % arguments

% !todo: validate input arguments

zoned_data = NameValuePair.ZonedData;

x_specified_vec = {zoned_data(:).x_specified};
vx_specified_vec = {zoned_data(:).vx_specified};
t_identified_vec = {zoned_data(:).t_identified};
xt_identified_vec = {zoned_data(:).xt_identified};
vt_identified_vec = {zoned_data(:).vt_identified};

%%

num_zones = numel(zoned_data);

fig = figure(WindowStyle="normal");
fig.Position(3:4) = [800, num_zones*600];  % width height
v_layout = tiledlayout(fig, "vertical");
for zone_k = 1 : num_zones

  profile_table = zoned_data(zone_k).RefinedSpeedProfile;

  t_ax = nexttile(v_layout);

  % Do nothing with title if ZoneTitleMode is "off".
  if NameValuePair.ZoneTitleMode == "auto"
    title(t_ax, "Zone " + zone_k)
  elseif NameValuePair.ZoneTitleMode == "specify"
    title(t_ax, NameValuePair.ZoneTitleText)
  end  % if

  hold(t_ax, "on")
  grid(t_ax, "on")
  scatter(t_ax, profile_table.x, profile_table.v, 40, "filled", "o", LineWidth=1)
  scatter(t_ax, x_specified_vec{zone_k}, vx_specified_vec{zone_k}, 140, "x", LineWidth=1.4)
  legend(t_ax, ["Refined", "Specified"], Location="northeastoutside")
  axis(t_ax, "padded")
  xlim([x_specified_vec{zone_k}(1), x_specified_vec{zone_k}(end)])
  xlabel(t_ax, "x")
  ylabel(t_ax, "v(x)")

  t_ax = nexttile(v_layout);

  scatter(t_ax, profile_table.t, profile_table.v, 20, "filled", "o", LineWidth=1)
  hold(t_ax, "on")
  scatter(t_ax, t_identified_vec{zone_k}, vt_identified_vec{zone_k}, 140, "x", LineWidth=1.4)
  legend(t_ax, ["Refined", "Identified"], Location="northeastoutside")
  grid(t_ax, "on")
  axis(t_ax, "padded")
  xlim([profile_table.t(1), profile_table.t(end)])
  xlabel(t_ax, "t")
  ylabel(t_ax, "v(t)")

  position_table = zoned_data(zone_k).PositionInTime;

  t_ax = nexttile(v_layout);

  scatter(t_ax, position_table.t, position_table.x, 20, "filled", "o", LineWidth=1)
  hold(t_ax, "on")
  scatter(t_ax, t_identified_vec{zone_k}, xt_identified_vec{zone_k}, 140, "x", LineWidth=1.4)
  legend(t_ax, ["Refined", "Identified"], Location="northeastoutside")
  grid(t_ax, "on")
  axis(t_ax, "padded")
  xlim([profile_table.t(1), position_table.t(end)])
  xlabel(t_ax, "t")
  ylabel(t_ax, "x(t)")
end  % for

if nargout == 0
  clear fig
end  % if
end  % function
