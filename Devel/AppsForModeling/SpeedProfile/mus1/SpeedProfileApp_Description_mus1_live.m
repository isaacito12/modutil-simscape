%[text] # Speed Profile App
%[text] Use the speed profile app to convert a speed profile over position, $v(x)$, to a speed profile over time, $v(t)$. The app shows both profiles next to the parameters and updates them when a parameter changes. The computation is that of `mus1.sim.SpeedProfile.getTimedProfile`.
%[text] ## Parameters
%[text] - **Horizontal position, x** and **Speed, v**: the specified points of the profile. The positions must be strictly ascending. Where the speed is zero, the profile is split into zones: the vehicle stops there.
%[text] - **Zero speed threshold**: a speed whose magnitude is below this value counts as a stop.
%[text] - **Maximum step**: the largest distance between two refined points. It sets only where the profile is sampled, not the times of the specified points.
%[text] - **Zone timing**: how the zones are placed in time. With **Stop duration**, each zone starts the stop duration after the previous zone ends. With **Zone start time**, each zone starts at the given time. The checkbox icon next to the field of the selected mode is checked, and only that field is used. The other field stays editable, so you can prepare its value before you switch the mode.
%[text] ## Plots
%[text] - **Speed over position, v(x)**: the refined profile, the specified points, and the boundaries between zones.
%[text] - **Speed over time, v(t)**: the refined profile, the specified points at their times, and the stops between zones (shaded).
%[text] Use **Open in figure window** to show both plots in a figure window. To make the same plot in a script, use `mus1.sim.SpeedProfile.plotTimedProfile`.
%[text] ## Errors
%[text] If the parameters are invalid, for example if the interpolated speed becomes negative between two specified points, the status line below the derived values shows the message, and the plots keep the last valid result. The limitations are listed in the help of `mus1.sim.SpeedProfile.getTimedProfile`.
%[text]
%[text] *Copyright 2026 The MathWorks, Inc.*

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
