function Result = buildZoneData(NameValuePair)

% The k-th refined speed is derived with the mid-point formula from the specified v[k] and v[k+1].
% For example, if v[1]=0 and v[2]=1, v_refined[1]=0.5.
% The final refined speed V_refined[end] is v[end] because there is no v[end+1].

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) {mustBeA(NameValuePair.HorizontalPosition, ["double" "cell"])} = {[0 1 2], [2 3 4 5], [5 6 7]}
  NameValuePair.SpeedProfile (1,:) {mustBeA(NameValuePair.SpeedProfile, ["double" "cell"])} = {[0 1 0], [0 1 1 0], [0 1 0]}

  % ZeroSpeedThreshold is used to determine horizontal zones.
  % ZeroSpeedThreshold is ignored if HorizontalPosition has only one zone.
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6

  NameValuePair.NumInterpPoints (1,:) double {mustBePositive, mustBeInteger} = 100
  NameValuePair.InitialTime (1,:) double {mustBeNonnegative} = 0

  NameValuePair.InitialMoveDuration (1,:) double {mustBeNonnegative} = 0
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

if isscalar(NameValuePair.NumInterpPoints)
  num_xpoints = NameValuePair.NumInterpPoints * ones(1, num_zones);
else
  num_xpoints = NameValuePair.NumInterpPoints;
  if length(num_xpoints) ~= num_zones
    id = errorID + "InvalidNumInterpPoints";
    msg = mus1.CodeUtil.i18n("NumInterpPoints must be either a scalar or a vector whose length is the same as HorizontalPosition.");

    throw(MException(id, msg))

  end  % if
end  % if

if isscalar(NameValuePair.InitialTime)
  t_start = NameValuePair.InitialTime * ones(1, num_zones);
else
  t_start = NameValuePair.InitialTime;
  if length(t_start) ~= num_zones
    id = errorID + "InvalidInitialTime";
    msg = mus1.CodeUtil.i18n("InitialTime must be either a scalar or a vector whose length is the same as HorizontalPosition.");

    throw(MException(id, msg))

  end  % if
end  % if

if isscalar(NameValuePair.InitialMoveDuration)
  initial_move_duration = NameValuePair.InitialMoveDuration * ones(1, num_zones);
else
  initial_move_duration = NameValuePair.InitialMoveDuration;
  if length(initial_move_duration) ~= num_zones
    id = errorID + "InvalidInitialMoveDuration";
    msg = mus1.CodeUtil.i18n("InitialMoveDuration must be either a scalar or a vector whose length is the same as HorizontalPosition.");

    throw(MException(id, msg))

  end  % if
end  % if

%%

Result = struct;

for zone_k = 1 : num_zones
  x_specified_vec = zoned_data.ZonedX{zone_k};
  vx_specified_vec = zoned_data.ZonedV{zone_k};

  data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
    HorizontalPosition = x_specified_vec, ...
    SpeedProfile = vx_specified_vec, ...
    SpeedThreshold = speed_threshold, ...
    InitialTime = t_start(zone_k), ...
    InitialMoveDuration = initial_move_duration(zone_k), ...
    NumInterp = num_xpoints(zone_k) );

  Result(zone_k).Table1 = data.Table1;
  Result(zone_k).Table2 = data.Table2;
  Result(zone_k).Table3 = data.Table3;

end  % for
end  % function
