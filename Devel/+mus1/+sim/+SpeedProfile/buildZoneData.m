function Result = buildZoneData(NameValuePair)
% buildZoneData  Time-based speed profile of each zone.
%
%   Result = mus1.sim.SpeedProfile.buildZoneData(HorizontalPosition=x, SpeedProfile=v)
%   splits the profile into zones and returns a struct array with one element per zone.
%   Table1 has the refined position XRefined, the speed VRefined, and the time TDerived.
%   Table2 has the differences DXRefined and DTRefined. Table3 has the specified points and
%   their times TIdentified. The times are absolute, so spliceZones only joins the tables.
%
%   The options ZoneTiming, StopDuration, ZoneStartTime, and MaxStep, and how the speed and
%   the time are computed, are described in mus1.sim.SpeedProfile.getTimedProfile.
%
%   In short: v(x) is the makima interpolation of the specified points (see
%   buildSingleZoneData), so it passes through every specified point and v(t) is smooth. On
%   the first and the last segments, v(t) is a cubic in time instead, which joins makima
%   smoothly, starts or stops in finite time, and is continuous in the end speeds (no jump at
%   the zero speed threshold). The time follows from the specified points, independently of
%   MaxStep. The limitations (zero speed only at the zone ends, the meaning of
%   ZeroSpeedThreshold, and the shape of the end caps) are listed in getTimedProfile.
%
%   See also mus1.sim.SpeedProfile.getTimedProfile, mus1.sim.SpeedProfile.spliceZones

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) {mustBeA(NameValuePair.HorizontalPosition, ["double" "cell"])} = {[0 1 2], [2 3 4 5], [5 6 7]}
  NameValuePair.SpeedProfile (1,:) {mustBeA(NameValuePair.SpeedProfile, ["double" "cell"])} = {[0 1 0], [0 1 1 0], [0 1 0]}

  % ZeroSpeedThreshold is used only to split vector input into zones: a speed with
  % |v| < ZeroSpeedThreshold is a stop (set to v = 0), and the zones meet there.
  % It is ignored if HorizontalPosition and SpeedProfile are cell arrays.
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6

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
  % No default value, so that it can be detected whether it is specified.
  NameValuePair.StopDuration (1,:) double {mustBeNonnegative}

  % Time at which each zone starts. Must not be earlier than the end of the previous zone.
  % Required if ZoneTiming is "ZoneStartTime", and not allowed otherwise.
  NameValuePair.ZoneStartTime (1,:) double {mustBeNonnegative}
end  % arguments

arguments (Output)
  Result (1,:) struct
end  % arguments

errorID = "buildZoneData:";

speed_threshold = NameValuePair.ZeroSpeedThreshold;

if class(NameValuePair.HorizontalPosition) == "double"
  if class(NameValuePair.SpeedProfile) ~= "double"
    id = errorID + "SpeedProfileMustBeDouble";
    msg = mus1.CodeUtil.i18n("SpeedProfile must be of type double when HorizontalPosition is of type double.");

    throw(MException(id, msg))

  end  % if

  zoned_data = mus1.sim.SpeedProfile.getZones( ...
    HorizontalPosition = NameValuePair.HorizontalPosition, ...
    SpeedProfile       = NameValuePair.SpeedProfile, ...
    ZeroSpeedThreshold = speed_threshold );

  num_zones = zoned_data.NumZones;

else
  % NameValuePair.HorizontalPosition is a cell array.

  zoned_data = struct;
  zoned_data.ZonedX = NameValuePair.HorizontalPosition;
  zoned_data.ZonedV = NameValuePair.SpeedProfile;

  num_zones = numel(NameValuePair.HorizontalPosition);

end  % if
for zone_k = 1 : num_zones
  vk_vec = zoned_data.ZonedV{zone_k};
  if (vk_vec(1) < 0) || (vk_vec(end) < 0)
    id = errorID + "FirstAndLastSpeedProfileMustBeNonnegative";
    msg = mus1.CodeUtil.i18n("The first and last speed values in each zone must be non-negative. Zone:") + " " + zone_k;

    throw(MException(id, msg))

  end  % if
  if any(vk_vec(2:end-1) <= 0)
    id = errorID + "SpeedProfileMustBePositive";
    msg = mus1.CodeUtil.i18n("Speed values excluding the first and last ones in each zone must be positive. Zone:") + " " + zone_k;

    throw(MException(id, msg))

  end  % if

end  % for

% Number of refined points in each zone.
% The small tolerance keeps round-off from adding a point, e.g. 4/(1/6) = 24.000000000000004.
num_xpoints = cellfun(@(x) ceil((x(end) - x(1)) / NameValuePair.MaxStep - 1e-9) + 1, zoned_data.ZonedX);

zone_timing = NameValuePair.ZoneTiming;

if zone_timing == "StopDuration"
  if isfield(NameValuePair, "ZoneStartTime")
    id = errorID + "MismatchedTimingOption";
    msg = mus1.CodeUtil.i18n("ZoneStartTime can be specified only if ZoneTiming is ""ZoneStartTime"".");

    throw(MException(id, msg))

  end  % if

  if not(isfield(NameValuePair, "StopDuration"))
    stop_duration = zeros(1, num_zones - 1);
  elseif isscalar(NameValuePair.StopDuration)
    stop_duration = NameValuePair.StopDuration * ones(1, num_zones - 1);
  else
    stop_duration = NameValuePair.StopDuration;
    if length(stop_duration) ~= num_zones - 1
      id = errorID + "InvalidStopDuration";
      msg = mus1.CodeUtil.i18n("StopDuration must be either a scalar or a vector whose length is the number of zones minus one.");

      throw(MException(id, msg))

    end  % if
  end  % if

else
  % zone_timing == "ZoneStartTime"

  if isfield(NameValuePair, "StopDuration")
    id = errorID + "MismatchedTimingOption";
    msg = mus1.CodeUtil.i18n("StopDuration can be specified only if ZoneTiming is ""StopDuration"".");

    throw(MException(id, msg))

  end  % if

  if not(isfield(NameValuePair, "ZoneStartTime"))
    id = errorID + "MissingZoneStartTime";
    msg = mus1.CodeUtil.i18n("ZoneStartTime must be specified if ZoneTiming is ""ZoneStartTime"".");

    throw(MException(id, msg))

  end  % if

  zone_start_time = NameValuePair.ZoneStartTime;
  if length(zone_start_time) ~= num_zones
    id = errorID + "InvalidZoneStartTime";
    msg = mus1.CodeUtil.i18n("ZoneStartTime must be a vector whose length is the number of zones.");

    throw(MException(id, msg))

  end  % if
end  % if

%%

Result = struct;

for zone_k = 1 : num_zones
  x_specified_vec = zoned_data.ZonedX{zone_k};
  vx_specified_vec = zoned_data.ZonedV{zone_k};

  % The start time of zone k depends on the end time of zone k-1.
  if zone_timing == "StopDuration"
    if zone_k == 1
      t_start = 0;
    else
      t_start = t_end_prev + stop_duration(zone_k - 1);
    end  % if
  else
    t_start = zone_start_time(zone_k);
    if (zone_k > 1) && (t_start < t_end_prev)
      id = errorID + "OverlappingZones";
      msg = mus1.CodeUtil.i18n("ZoneStartTime must not be earlier than the end time of the previous zone. Zone:") + " " + zone_k;

      throw(MException(id, msg))

    end  % if
  end  % if

  data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
    HorizontalPosition = x_specified_vec, ...
    SpeedProfile = vx_specified_vec, ...
    InitialTime = t_start, ...
    NumInterp = num_xpoints(zone_k) );

  t_end_prev = data.Table1.TDerived(end);

  Result(zone_k).Table1 = data.Table1;
  Result(zone_k).Table2 = data.Table2;
  Result(zone_k).Table3 = data.Table3;

end  % for
end  % function
