% Parameters for the Speed Profile App.

% Copyright 2026 The MathWorks, Inc.

% Speed Profile App's parameters such as "Horizontal position" and "Speed" can refer to
% base workspace variables.
%
% This script creates a variable of SpeedProfileAppParameters, which provides predefined
% fields for the app parameters and tab-completion for edit.
% The app can also read these fields with the "Get" button all at once.
SpeedParams = mus2.sim.SpeedProfile.SpeedProfileAppParameters;

% -----------------------------------------------------------------------------
% Speed over position, v(x)

% Three zones: the vehicle stops at x = 4 and x = 9.
SpeedParams.HorizontalPosition = [0 1 3 4 5 7 8 9 10 12 13];
SpeedParams.SpeedProfile       = [0 2 2 0 3 3 3 0  1  1  0];

% Speeds below this value are treated as 0.
SpeedParams.ZeroSpeedThreshold = 1e-6;

% Maximum step of the refined positions.
SpeedParams.MaxStep = 1/4;

% -----------------------------------------------------------------------------
% Zone timing

% Place the zones at given start times ("ZoneStartTime"),
% or after stops of given durations ("StopDuration").
SpeedParams.ZoneTiming = "ZoneStartTime";

% One start time per zone.
SpeedParams.ZoneStartTime = [0 5 12];

% One duration per stop (used with ZoneTiming = "StopDuration").
SpeedParams.StopDuration = [1 2];
