function Data = buildSingleZoneData(NameValuePair)

% Copyright 2026 The MathWorks, inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) double = [0 1 2 3 4]
  NameValuePair.SpeedProfile (1,:) double {mustBeNonnegative} = [1 5 2 3 0]
  NameValuePair.SpeedThreshold (1,1) double {mustBeNonnegative} = 1e-6

  NameValuePair.InitialTime (1,1) double {mustBeNonnegative} = 0

  % The time to move from x(1)==x_refined(1) to x_refined(2).
  % This is used only if vx(1)<=speed_threshold, i.e., ignored if vx(1)>speed_threshold.
  NameValuePair.InitialMoveDuration (1,1) double {mustBeNonnegative} = 1

  % Number of interpolation points
  NameValuePair.NumInterp (1,1) {mustBeInteger, mustBePositive} = 200
end  % arguments

arguments (Output)
  Data (1,1) struct
end  % arguments

errorID = "buildSingleZoneData:";

% x = [0 1 2 3 4];
% x = [1 2 3 4 5];
x = NameValuePair.HorizontalPosition;

% vx in one zone is allowed to be 0 at vx(1) and/or vx(end) only.
% Note that a speed profile such as vs = [0 0 0 1 0] is invalid if
% the profile is for a single zone.
% vx = [2 2 2 2 2];
% vx = [2 2 2 2 0];
% vx = [0 2 2 2 2];
% vx = [0 2 2 2 0];
% vx = [0 5 2 3 0];
% vx = [1 5 2 3 0];
vx = NameValuePair.SpeedProfile;

% Initial time at x(1)
% t_ini = 0;
% t_ini = 2;
t_ini = NameValuePair.InitialTime;

% vx is treated as 0 below this threshold.
% speed_threshold = 1e-6;
speed_threshold = NameValuePair.SpeedThreshold;

% initial_move_duration is used if vx(1) is below the speed threshold.
% Otherwise ignored.
% initial_move_duration = 0;
% initial_move_duration = 0.2;
initial_move_duration = NameValuePair.InitialMoveDuration;

num_interp = NameValuePair.NumInterp;

%%

if vx(1) > speed_threshold
  dt_ini = 0;
else
  dt_ini = initial_move_duration;
end  % if

x_refined = linspace(x(1), x(end), num_interp);
if vx(1) <= speed_threshold
  x_refined(1) = x(1);
end  % if
if vx(end) <= speed_threshold
  x_refined(end) = x(end);
end  % if
XRefined = x_refined';

dx_refined = diff(x_refined);
DXRefined = dx_refined';

vx_refined = interp1(x, vx, x_refined, "makima");
% vx_refined can contain negative elements, but they must be rejected.
if any(vx_refined < 0)
  id = errorID + "NegativeSpeedNotAllowed";
  msg = mus1.CodeUtil.i18n("Refinement of speed profile yielded negative speed, which not allowed.");

  throw(MException(id, msg))

end  % if
if vx(1) <= speed_threshold
  vx_refined(1) = 0;
end  % if
VRefined = vx_refined';

% dt_refined is infinity if vx_refined is 0.
% By design, vx_refined can be 0 at vx_refined(1) and/or vx_refined(end) only.
dt_refined = dx_refined ./ vx_refined(1:end-1);
if vx(1) <= speed_threshold
  dt_refined(1) = dt_ini;
end  % if
DTRefined = dt_refined';

t_derived = [t_ini, cumsum(dt_refined)+t_ini];
TDerived = t_derived';

% Validation: back-calculate horizontal position from derived speed and time.
dx_derived = vx_refined(1:end-1) .* dt_refined;
if vx(1) <= speed_threshold
  x_derived = [cumsum(dx_derived)+x(1), x(end)];
else
  x_derived = [x(1), cumsum(dx_derived)+x(1)];
end  % if
if vx(end) <= speed_threshold
  x_derived(end) = x(end);
end  % if
assert(all(abs(x_refined - x_derived) < 1e-10))  % Important assertion!

t_identified = interp1(x_derived, t_derived, x, "linear");
TIdentified = t_identified';

Data.Table1 = table(XRefined, VRefined, TDerived);
Data.Table1.Properties.Description = "Refined horizontal position x, speed v, and time t";

Data.Table2 = table(DXRefined, DTRefined);
Data.Table2.Properties.Description = "Difference of consecutive horizontal positions dx and time points dt";

X = x';
V = vx';
Data.Table3 = table(X, V, TIdentified);
Data.Table3.Properties.Description = "Specified horizontal position vector and speed vector, together with corresponding time points";

end  % function
