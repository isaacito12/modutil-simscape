% Parameters of the road and of the speed profile on the same horizontal positions.
% Scenario 1: one zone, from rest at the start of the road to rest at its end.
%
% Units: positions in m, speeds in m/s, so the times of the Speed Profile App are in s.
% The validation scripts set the same units in the blocks.

% Copyright 2026 The MathWorks, Inc.

% -----------------------------------------------------------------------------
% Road (Road Grade Profile block)

% Uphill from 2 km to 20 km, downhill from 22 km to 40 km, 2 % at most.
Road.HorizontalPosition = 1000*[0 1 2, 10 11 12, 20 21 22, 30 31 32, 40 41 42];
Road.GradePercent       =      [0 0 0,  2  2  2,  0  0  0, -2 -2 -2,  0  0  0];
Road.InterpolationMethod = simscape.enum.interpolation.smooth;
Road.LeftElevation = 0;

% -----------------------------------------------------------------------------
% Speed over position, v(x) (Speed Profile App)

SpeedParams = mus1.sim.SpeedProfile.SpeedProfileAppParameters;

% Slower uphill, faster downhill.
SpeedParams.HorizontalPosition = Road.HorizontalPosition;
SpeedParams.SpeedProfile       = [0 10 10, 8 8 8, 10 10 10, 14 14 14, 10 5 0];

SpeedParams.ZeroSpeedThreshold = 1e-6;
SpeedParams.MaxStep = 50;
SpeedParams.ZoneTiming = "StopDuration";
SpeedParams.StopDuration = 0;
