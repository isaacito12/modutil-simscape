function setMinimumYRange(parent, ydata, nvpairs)
% Add an invisible plot to prevent the y-axis range from getting too narrow.

% Copyright 2021-2026 The MathWorks, Inc.

arguments (Input)
  parent (1,1) matlab.graphics.axis.Axes
  ydata (1,:) double

  % Y range threshold to make an invisible plot to keep the Y range large enough.
  % If the Y range of the specified ydata is larger than this threshold,
  % no invisible plot is made.
  nvpairs.dy_threshold (1,1) double {mustBePositive}

  % Y range to use in the plot if the invisible data is used.
  % If this is not specified, dy_threshold value is used.
  nvpairs.dy_plot (1,1) double {mustBePositive}
end  % arguments

dy_threshold = nvpairs.dy_threshold;

if ~isfield(nvpairs, 'dy_plot')
  dy_plot = dy_threshold;
else
  dy_plot = nvpairs.dy_plot;
end  % if

y_hi = max(ydata);
y_lo = min(ydata);
dy_data = y_hi - y_lo;
if abs(dy_data) < dy_threshold
  y_mean = (y_hi + y_lo) / 2;

  % Avoid using xlim for the xdata in plot because x plot range can change.
  x_l = xlim(parent);
  dx = x_l(end) - x_l(1);

  plot(parent, [-dx/4, dx/4]+x_l(1)+dx/2, [y_mean-dy_plot/2, y_mean+dy_plot/2], LineStyle="none", Marker="none")
end  % if
end  % function
