function Result = getTimedProfile(NameValuePair)
% getTimedProfile  Speed profile over position, converted to a profile over time.
%
%   Result = mus2.sim.SpeedProfile.getTimedProfile(HorizontalPosition=x, SpeedProfile=v)
%   returns a table with the refined position XRefined, the speed VRefined, and the time
%   TDerived at which the position is reached. The time follows from dt = dx/v.
%
%   Zones
%     A zone is a part of the profile that starts and ends at rest or at the ends of the
%     profile. If HorizontalPosition and SpeedProfile are vectors, they are split into zones
%     where |v| is below ZeroSpeedThreshold (such a speed is set to 0). If they are cell
%     arrays, each cell is one zone. Inside a zone, the speed must be positive. The zones are
%     computed separately (see buildZoneData) and joined in one table.
%
%   Placing the zones in time (ZoneTiming)
%     "StopDuration" (default): zone 1 starts at t = 0, and each later zone starts
%       StopDuration after the previous zone ends. StopDuration is the time at rest between the
%       end of a zone and the start of the next zone; a scalar applies to every gap. If it is
%       not specified, the zones are back to back.
%     "ZoneStartTime": ZoneStartTime is the time at which each zone starts. It must not be
%       earlier than the end of the previous zone.
%     The option of the other mode is ignored, so both options can always be passed (its
%     sign is still checked). ZoneStartTime alone does not select its mode: set ZoneTiming
%     to "ZoneStartTime" as well.
%     A stop appears as three rows at the same position, all with v = 0: the end of the
%     zone, a row halfway in time, and the start of the next zone. With three equal speeds in a row, makima interpolation of v(t) stays at
%     0 during the whole stop; with two, it would dip below 0. For back-to-back zones, the
%     duplicate row is removed, and there is no stop. If a joint speed is not 0, the two rows
%     are kept without a middle row.
%
%   Resolution (MaxStep)
%     The refined points of each zone are at most MaxStep apart. Between the second and the
%     second-to-last specified points, they are equally spaced in x. On the first and the last
%     segments (see "Starting from and stopping at rest"), they are equally spaced in time, so
%     that a lookup table that interpolates v(t) between them also gets the distance right
%     near rest; these segments have more points than equal spacing in x would give. MaxStep
%     only sets where the profile is sampled: the time at the specified points does not depend
%     on it.
%
%   Speed between the specified points
%     v(x) is the makima interpolation of the specified points. It passes through every
%     specified point, and v(t) is smooth. On a segment between specified points, the time is
%     the integral of 1/v over x, computed with integral.
%
%   Starting from and stopping at rest
%     With v = 0 at a zone end, dt = dx/v would take infinite time to leave rest. Therefore, the
%     first and the last segments of each zone are end caps: v is a cubic in time from the end
%     speed (zero or not) that joins makima smoothly in speed and acceleration, covers the
%     segment length, and has the smallest integral of the squared acceleration. The time is
%     finite and continuous in the end speeds, so a tiny end speed gives almost the same time as 0.
%
%   Limitations
%     - Zero speed is allowed only at the ends of a zone. In vector input, a zero splits the
%       profile into zones. In cell input, a speed of 0 or less inside a cell is an error
%       (SpeedProfileMustBePositive).
%     - ZeroSpeedThreshold decides what counts as a stop in vector input. A speed at or above it
%       is a slow pass, not a stop: v = [0 2 1e-3 2 0] over x = 0:4 takes about 45.6 instead of
%       4 for [0 2 0 2 0].
%     - makima must stay positive between the specified points. If it dips to 0 or below, for
%       example for v = [0 6 0.3 0.3 6 0] over x = 0:5, the call errors
%       (NegativeSpeedNotAllowed).
%     - If makima rises steeply at the inner end of an end cap, the smoothest cap is not
%       monotonic. For x = [0 1 2] and v = [0 1 30], the speed overshoots to about 2.06 and
%       almost stops again (about 0.016) before it reaches 1 at x = 1. For v = [0 1 v3], there
%       is no dip up to v3 = 3. The speed stays nonnegative, and it passes through the
%       specified points.
%
%   See also mus2.sim.SpeedProfile.buildZoneData, mus2.sim.SpeedProfile.buildSingleZoneData

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) {mustBeA(NameValuePair.HorizontalPosition, ["double" "cell"])} = {[0 1 2], [2 3 4 5], [5 6 7]}
  NameValuePair.SpeedProfile (1,:) {mustBeA(NameValuePair.SpeedProfile, ["double" "cell"])} = {[0 1 0], [0 1 1 0], [0 1 0]}

  % ZeroSpeedThreshold is used only to split vector input into zones: a speed with
  % |v| < ZeroSpeedThreshold is a stop (set to v = 0), and the zones meet there.
  % It is ignored if HorizontalPosition and SpeedProfile are cell arrays.
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6

  % Maximum distance between two refined points, in the unit of HorizontalPosition.
  % Each zone of length L gets a grid of ceil(L/MaxStep) + 1 equally spaced points, so the
  % resolution is the same in every zone and does not depend on how the profile is split into
  % zones. The first and the last segments are sampled equally in time instead.
  NameValuePair.MaxStep (1,1) double {mustBePositive} = 0.1

  % ZoneTiming selects how the zones are placed in time.
  % "StopDuration": zone 1 starts at t = 0, and each later zone starts StopDuration after the previous zone ends.
  % "ZoneStartTime": each zone starts at ZoneStartTime.
  NameValuePair.ZoneTiming (1,1) string {mustBeMember(NameValuePair.ZoneTiming, ["StopDuration" "ZoneStartTime"])} = "StopDuration"

  % Time at rest between the end of a zone and the start of the next zone; a scalar applies to every gap.
  % Used only if ZoneTiming is "StopDuration". If not specified, it is 0.
  % No default value, so that buildZoneData can detect whether it is specified.
  NameValuePair.StopDuration (1,:) double {mustBeNonnegative}

  % Time at which each zone starts. Must not be earlier than the end of the previous zone.
  % Required if ZoneTiming is "ZoneStartTime", and ignored otherwise.
  NameValuePair.ZoneStartTime (1,:) double {mustBeNonnegative}
end  % arguments

arguments (Output)
  Result
end  % arguments

% Pass only the specified StopDuration/ZoneStartTime through, so that buildZoneData can detect whether they are specified.
name_value_cell = namedargs2cell(NameValuePair);
zoned_data = mus2.sim.SpeedProfile.buildZoneData(name_value_cell{:});

Result = mus2.sim.SpeedProfile.spliceZones(zoned_data(:).Table1);

end  % function
