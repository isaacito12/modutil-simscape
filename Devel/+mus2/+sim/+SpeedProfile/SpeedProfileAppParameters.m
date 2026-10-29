classdef SpeedProfileAppParameters
  % Properties for the parameters of the Speed Profile App.
  %
  % Use this class to conveniently define struct fields that are used as app parameters.
  % The app reads them all at once with the "Get" button. A struct with the same field names
  % also works, and a struct with some of the fields loads only these fields.
  % The default values are those of the app.
  %
  %   See also mus2.sim.SpeedProfile.SpeedProfileAppMain, mus2.sim.SpeedProfile.getTimedProfile

  % Copyright 2026 The MathWorks, Inc.

  properties

    % Horizontal positions of the specified points, x.
    HorizontalPosition (1,:) double {mustBeReal, mustBeFinite} = [0 1 3 4 5 7 8]

    % Speeds at the specified points, v(x).
    % A speed of 0 (up to ZeroSpeedThreshold) ends a zone.
    SpeedProfile (1,:) double {mustBeReal, mustBeFinite} = [0 2 2 0 3 3 0]

    % Speeds whose magnitude is below this value are treated as 0.
    ZeroSpeedThreshold (1,1) double {mustBeReal, mustBeNonnegative} = 1e-6

    % Maximum step of the refined positions.
    MaxStep (1,1) double {mustBeReal, mustBePositive} = 1/4

    % How the zones are placed in time, "StopDuration" or "ZoneStartTime".
    ZoneTiming (1,1) string {mustBeMember(ZoneTiming, ["StopDuration", "ZoneStartTime"])} = "StopDuration"

    % Duration of the stop between zones (used with ZoneTiming = "StopDuration").
    StopDuration (1,:) double {mustBeReal, mustBeNonnegative} = 0

    % Start time of each zone (used with ZoneTiming = "ZoneStartTime").
    ZoneStartTime (1,:) double {mustBeReal, mustBeFinite} = [0 5]

  end  % properties
end  % classdef
