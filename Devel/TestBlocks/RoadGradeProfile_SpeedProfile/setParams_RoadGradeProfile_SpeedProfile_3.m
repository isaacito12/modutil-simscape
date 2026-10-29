% Parameters of the road and of the speed profile on the same horizontal positions.
% Scenario 3: two zones, with a stop on the 2 % upslope at 11 km. The model has no brakes:
% during the stop, the speed controller holds the vehicle with the motor torque.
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

SpeedParams = mus2.sim.SpeedProfile.SpeedProfileAppParameters;

% The speed of 0 at 11 km ends the first zone. The grade is 2 % there (from 10 km to 12 km).
SpeedParams.HorizontalPosition = Road.HorizontalPosition;
SpeedParams.SpeedProfile       = [0 10 10, 8 0 8, 10 10 10, 14 14 14, 10 5 0];

SpeedParams.ZeroSpeedThreshold = 1e-6;
SpeedParams.MaxStep = 50;

% Stop for 60 s between the zones.
SpeedParams.ZoneTiming = "StopDuration";
SpeedParams.StopDuration = 60;
