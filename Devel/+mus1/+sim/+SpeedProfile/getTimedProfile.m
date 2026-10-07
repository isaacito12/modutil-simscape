function Result = getTimedProfile(NameValuePair)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) {mustBeA(NameValuePair.HorizontalPosition, ["double" "cell"])} = {[0 1 2], [2 3 4 5], [5 6 7]}
  NameValuePair.SpeedProfile (1,:) {mustBeA(NameValuePair.SpeedProfile, ["double" "cell"])} = {[0 1 0], [0 1 1 0], [0 1 0]}

  % ZeroSpeedThreshold is used to determine horizontal zones.
  % ZeroSpeedThreshold is ignored if HorizontalPosition has only one zone.
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6

  NameValuePair.InitialTime (1,:) double {mustBeNonnegative} = 0
  NameValuePair.InitialMoveDuration (1,:) double {mustBeNonnegative} = 0

  NameValuePair.NumInterpPoints (1,:) double {mustBePositive, mustBeInteger} = 100
end  % arguments

arguments (Output)
  Result
end  % arguments

zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
  HorizontalPosition = NameValuePair.HorizontalPosition, ...
  SpeedProfile = NameValuePair.SpeedProfile, ...
  ZeroSpeedThreshold = NameValuePair.ZeroSpeedThreshold, ...
  InitialTime = NameValuePair.InitialTime, ...
  InitialMoveDuration = NameValuePair.InitialMoveDuration, ...
  NumInterpPoints = NameValuePair.NumInterpPoints );

Result = mus1.sim.SpeedProfile.spliceZones(zoned_data(:).Table1);

end  % function
