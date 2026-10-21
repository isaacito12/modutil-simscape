function App = mus1_SpeedProfileApp(NameValuePair)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,1) string = "[0 1 3 4 5 7 8]"
  NameValuePair.SpeedProfile (1,1) string = "[0 2 2 0 3 3 0]"
  NameValuePair.ZeroSpeedThreshold (1,1) string = "1e-6"
  NameValuePair.MaxStep (1,1) string = "1/4"

  NameValuePair.ZoneTiming (1,1) string {mustBeMember(NameValuePair.ZoneTiming, ["StopDuration" "ZoneStartTime"])} = "StopDuration"
  NameValuePair.StopDuration (1,1) string = "0"
  NameValuePair.ZoneStartTime (1,1) string = "[0 5]"

  NameValuePair.AppParameterFileName (1,1) string = ""
  NameValuePair.AppParameterStructName (1,1) string = ""

  NameValuePair.BlockPath (1,1) string = ""
end  % arguments

arguments (Output)
  App mus1.sim.SpeedProfile.SpeedProfileAppMain {mustBeScalarOrEmpty}
end  % arguments

app_main = mus1.sim.SpeedProfile.SpeedProfileAppMain( ...
  HorizontalPosition = NameValuePair.HorizontalPosition, ...
  SpeedProfile = NameValuePair.SpeedProfile, ...
  ZeroSpeedThreshold = NameValuePair.ZeroSpeedThreshold, ...
  MaxStep = NameValuePair.MaxStep, ...
  ...
  ZoneTiming = NameValuePair.ZoneTiming, ...
  StopDuration = NameValuePair.StopDuration, ...
  ZoneStartTime = NameValuePair.ZoneStartTime, ...
  ...
  AppParameterFileName = NameValuePair.AppParameterFileName, ...
  AppParameterStructName = NameValuePair.AppParameterStructName, ...
  ...
  BlockPath = NameValuePair.BlockPath );

app_main.Window.HeaderUI.AppSourceName = mfilename;

if nargout > 0
  App = app_main;
end  % if
end  % function
