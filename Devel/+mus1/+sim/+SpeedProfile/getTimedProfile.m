function Result = getTimedProfile(NameValuePair)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) {mustBeA(NameValuePair.HorizontalPosition, ["double" "cell"])} = {[0 1 2], [2 3 4 5], [5 6 7]}
  NameValuePair.SpeedProfile (1,:) {mustBeA(NameValuePair.SpeedProfile, ["double" "cell"])} = {[0 1 0], [0 1 1 0], [0 1 0]}

  % ZeroSpeedThreshold is used to determine horizontal zones.
  % ZeroSpeedThreshold is ignored if HorizontalPosition has only one zone.
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6

  NameValuePair.InitialMoveDuration (1,:) double {mustBeNonnegative} = 0

  % Maximum distance between two refined points, in the unit of HorizontalPosition.
  % Each zone of length L gets ceil(L/MaxStep) + 1 equally spaced points, so the resolution
  % is the same in every zone and does not depend on how the profile is split into zones.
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
  % Required if ZoneTiming is "ZoneStartTime", and not allowed otherwise.
  NameValuePair.ZoneStartTime (1,:) double {mustBeNonnegative}
end  % arguments

arguments (Output)
  Result
end  % arguments

% Pass only the specified StopDuration/ZoneStartTime through, so that buildZoneData can check them.
name_value_cell = namedargs2cell(NameValuePair);
zoned_data = mus1.sim.SpeedProfile.buildZoneData(name_value_cell{:});

Result = mus1.sim.SpeedProfile.spliceZones(zoned_data(:).Table1);

end  % function
