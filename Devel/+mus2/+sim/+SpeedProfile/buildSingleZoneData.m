function Data = buildSingleZoneData(NameValuePair)
% buildSingleZoneData  Time-based speed profile of one zone.
%
%   Data = mus2.sim.SpeedProfile.buildSingleZoneData(HorizontalPosition=x, SpeedProfile=v)
%   returns Table1 (XRefined, VRefined, TDerived), Table2 (DXRefined, DTRefined), and Table3
%   (the specified X and V, and their times TIdentified) for one zone. The zone starts at
%   InitialTime.
%
%   NumInterp sets the grid of the refined points: NumInterp points equally spaced in x over the
%   zone. On the first and the last segments, the refined points are instead equally spaced in
%   time, and at most the grid step apart in x, so the zone can have more than NumInterp points.
%
%   The speed may be 0 only at the first and the last points (the zone starts from or stops at
%   rest, exactly at v = 0). Inside the zone, it must be positive. A zone with two points must
%   not start and stop at rest.
%
%   How the speed and the time are computed, and the limitations, are described in
%   mus2.sim.SpeedProfile.getTimedProfile.
%
%   See also mus2.sim.SpeedProfile.buildZoneData, mus2.sim.SpeedProfile.getTimedProfile

% Copyright 2026 The MathWorks, inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) double = [0 1 2 3 4]
  NameValuePair.SpeedProfile (1,:) double {mustBeNonnegative} = [1 5 2 3 0]

  NameValuePair.InitialTime (1,1) double {mustBeNonnegative} = 0

  % Number of points of the grid of the refined points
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

num_interp = NameValuePair.NumInterp;

%%

% The zone starts from rest if vx(1) == 0 and stops at rest if vx(end) == 0, exactly.
% No threshold is needed: the end caps make the time continuous in the end speeds, so a tiny
% end speed gives almost the same result as 0. Inside the zone, the speed must be positive,
% because dt = dx/v would take infinite time at v = 0.
if any(vx(2:end-1) <= 0)
  id = errorID + "SpeedProfileMustBePositive";
  msg = mus2.CodeUtil.i18n("Speed values excluding the first and last ones must be positive.");

  throw(MException(id, msg))

end  % if

num_points = numel(x);
starts_at_rest = vx(1) == 0;
stops_at_rest = vx(end) == 0;
if num_points == 2 && starts_at_rest && stops_at_rest
  id = errorID + "ZoneMustMove";
  msg = mus2.CodeUtil.i18n("A zone with two points must not start and stop at rest.");

  throw(MException(id, msg))

end  % if

% Grid of the refined points, equally spaced in x. The points of the cap segments are replaced
% below by points equally spaced in time.
x_refined = linspace(x(1), x(end), num_interp);

% The speed profile v(x) is the makima interpolation of the specified points. It passes
% through every specified (x, v) point and makes v(t) smooth, because the acceleration
% a = v*dv/dx is continuous.
vx_refined = interp1(x, vx, x_refined, "makima");

% The first and the last segments cannot follow makima if the zone starts from or stops at rest:
% with v(x0) = 0 and a finite slope s, dx/dt = s*(x - x0) near x0, so leaving rest would take
% infinite time. Just above zero speed, makima would leave the end speed only slowly, so the time
% would jump between v = 0 and a tiny end speed. Therefore the first and the last segments are always "end caps":
% v(t) is a cubic in time from the end speed (zero or not, see solveEndCap). It matches the speed
% and the acceleration of the makima profile at the inner end of the segment, so v(t) stays
% smooth there, and it covers the segment length exactly. The time is continuous in the speeds.
% A zone with two points has one segment, which is one cap from its slower end.
pp = makima(x, vx);
dx = diff(x);
slope = [pp.coefs(:,3)', ...
  3*pp.coefs(end,1)*dx(end)^2 + 2*pp.coefs(end,2)*dx(end) + pp.coefs(end,3)];

has_start_cap = num_points > 2 || vx(1) <= vx(2);
has_stop_cap = num_points > 2 || ~has_start_cap;

is_cap_segment = false(1, num_points-1);
is_cap_segment(1) = has_start_cap;
is_cap_segment(end) = is_cap_segment(end) || has_stop_cap;

% vx_refined can contain negative elements, but they must be rejected.
% Check the makima cubic of every moving segment, also between the refined points.
for k = find(~is_cap_segment)
  if minCubic(pp.coefs(k,:), dx(k)) <= 0
    id = errorID + "NegativeSpeedNotAllowed";
    msg = mus2.CodeUtil.i18n("Refinement of speed profile yielded negative speed, which not allowed.");

    throw(MException(id, msg))

  end  % if
end  % for

% Index k of the specified segment from x(k) to x(k+1) that contains each refined point.
segment_index = discretize(x_refined, x);

% Time on the moving segments: t(x) - t(x(k)) is the integral of 1/v from x(k) to x.
% Each specified segment is integrated on its own, together with its refined points, so the
% specified times do not depend on the refinement.
dt_identified = zeros(1, num_points-1);
dt_from_knot = zeros(size(x_refined));
for k = find(~is_cap_segment)
  is_in_segment = segment_index == k;
  x_length = [dx(k), x_refined(is_in_segment) - x(k)];
  t_segment = integral(@(s) x_length ./ ppval(pp, x(k) + s * x_length), 0, 1, ...
    ArrayValued = true, RelTol = 1e-10, AbsTol = 1e-12);
  dt_identified(k) = t_segment(1);
  dt_from_knot(is_in_segment) = t_segment(2:end);
end  % for

% Time on the cap segments. The stop cap is solved in reversed coordinates.
if has_start_cap
  cap_start = solveEndCap(vx(1), vx(2), vx(2) * slope(2), dx(1));
  dt_identified(1) = cap_start.Duration;
end  % if
if has_stop_cap
  cap_stop = solveEndCap(vx(end), vx(end-1), -vx(end-1) * slope(end-1), dx(end));
  dt_identified(end) = cap_stop.Duration;
end  % if

t_identified = t_ini + [0, cumsum(dt_identified)];
TIdentified = t_identified';

t_derived = t_identified(segment_index) + dt_from_knot;

% The refined points of the cap segments are equally spaced in time, not in x. A lookup table
% interpolates v(t) between the refined points: near rest, points equally spaced in x would be
% far apart in time where the speed changes fastest, and the integral of the interpolated v(t)
% would miss the distance. The cap points are also at most the grid step apart in x.
% The points of the moving segments stay on the grid. The knots next to the caps are always
% refined points; a grid point very close to such a knot is dropped, so that the times stay
% distinct after rounding.
grid_step = (x(end) - x(1)) / max(num_interp - 1, 1);
is_on_grid = ~is_cap_segment(segment_index);
if has_start_cap
  is_on_grid = is_on_grid & (x_refined > x(2) + 1e-9 * grid_step);
end  % if
if has_stop_cap
  is_on_grid = is_on_grid & (x_refined < x(end-1) - 1e-9 * grid_step);
end  % if
x_refined = x_refined(is_on_grid);
t_derived = t_derived(is_on_grid);
vx_refined = vx_refined(is_on_grid);

if has_start_cap
  [t_in_cap, x_in_cap, vx_in_cap] = sampleEndCap(cap_start, dx(1), grid_step);
  x_refined = [x(1) + x_in_cap, x_refined];
  t_derived = [t_identified(1) + t_in_cap, t_derived];
  vx_refined = [vx_in_cap, vx_refined];
end  % if
if has_stop_cap
  [t_in_cap, x_in_cap, vx_in_cap] = sampleEndCap(cap_stop, dx(end), grid_step);
  % With three points, the start cap already ends at the shared knot x(2).
  if has_start_cap && num_points == 3
    t_in_cap(end) = [];
    x_in_cap(end) = [];
    vx_in_cap(end) = [];
  end  % if
  x_refined = [x_refined, fliplr(x(end) - x_in_cap)];
  t_derived = [t_derived, fliplr(t_identified(end) - t_in_cap)];
  vx_refined = [vx_refined, fliplr(vx_in_cap)];
end  % if
% The ends of the zone are exactly the specified points.
x_refined([1 end]) = x([1 end]);

XRefined = x_refined';
DXRefined = diff(x_refined)';
TDerived = t_derived';
VRefined = vx_refined';

dt_refined = diff(t_derived);
DTRefined = dt_refined';

Data.Table1 = table(XRefined, VRefined, TDerived);
Data.Table1.Properties.Description = "Refined horizontal position x, speed v, and time t";

Data.Table2 = table(DXRefined, DTRefined);
Data.Table2.Properties.Description = "Difference of consecutive horizontal positions dx and time points dt";

X = x';
V = vx';
Data.Table3 = table(X, V, TIdentified);
Data.Table3.Properties.Description = "Specified horizontal position vector and speed vector, together with corresponding time points";

end  % function

function Cap = solveEndCap(StartSpeed, EndSpeed, EndAcceleration, Length)
% Speed over one segment from StartSpeed (zero or not) to EndSpeed, as a cubic in time tau:
%   v = EndSpeed * (u0 + P*s + Q*s^2 + R*s^3), with s = tau/Duration, u0 = StartSpeed/EndSpeed.
% EndSpeed, the acceleration EndAcceleration at s = 1, and the distance Length determine P, Q,
% and R for a given duration. The duration is the one with the smallest integral of a^2 over
% the segment, i.e., the smoothest motion, under v >= 0. From rest, the minimum often has
% a(0) = 0.
% In dimensionless form, w = Duration*EndSpeed/Length (2 at constant acceleration from rest)
% and sigma = EndAcceleration*Length/EndSpeed^2 (0.5 at constant acceleration from rest).

u0 = StartSpeed / EndSpeed;
sigma = EndAcceleration * Length / EndSpeed^2;

% P, Q, and R are linear in (w, 1, 1/w), so w*Cost is a Laurent polynomial in w with powers
% w^2 to w^-2, and w^4 times dCost/dw is a polynomial of degree 4. Its positive real roots
% are the candidates inside the feasible set (v >= 0).
p = [sigma, -6 - 6*u0, 12];
q = [-3*sigma, 15 + 9*u0, -24];
r = [2*sigma, -8 - 4*u0, 12];
cost_times_w = conv(p, p) + 2*conv(p, q) + (4*conv(q, q) + 6*conv(p, r))/3 + ...
  3*conv(q, r) + 9*conv(r, r)/5;
w_candidate = roots(cost_times_w .* (1:-1:-3))';
if u0 == 0
  % From rest, the boundary a(0) = 0 of the feasible set is known exactly.
  w_candidate = [w_candidate, roots(p)'];
end  % if
w_candidate = real(w_candidate(abs(imag(w_candidate)) <= 1e-12 * abs(w_candidate) & ...
  real(w_candidate) > 0));

% The minimum can also be on another part of the boundary of the feasible set. Find the
% boundary points on a grid around the duration of constant acceleration, w = 2/(1 + u0),
% and refine them by bisection.
w_grid = 2 / (1 + u0) * logspace(-3, 3, 601);
is_feasible = arrayfun(@(w) isfinite(capCost(w, u0, sigma)), w_grid);
for k = find(is_feasible(1:end-1) ~= is_feasible(2:end))
  w_feasible = w_grid(k + ~is_feasible(k));
  w_infeasible = w_grid(k + is_feasible(k));
  for iteration = 1:60
    w_mid = (w_feasible + w_infeasible) / 2;
    if isfinite(capCost(w_mid, u0, sigma))
      w_feasible = w_mid;
    else
      w_infeasible = w_mid;
    end  % if
  end  % for
  w_candidate(end+1) = w_feasible; %#ok<AGROW>
end  % for

cost_candidate = arrayfun(@(w) capCost(w, u0, sigma), w_candidate);
[cost_min, k] = min(cost_candidate);
if isempty(cost_min) || ~isfinite(cost_min)
  % e.g., x = [0 1 2] and v = [0 1 30] (sigma = 11): the speed rises too steeply next to
  % the end point.
  id = "buildSingleZoneData:EndTransitionNotFound";
  msg = mus2.CodeUtil.i18n("Speed profile is too steep next to an end point to start or stop smoothly. Add points near the end point.");

  throw(MException(id, msg))

end  % if
w = w_candidate(k);

[~, pqr] = capCost(w, u0, sigma);
Cap.Duration = w * Length / EndSpeed;
Cap.Speed = EndSpeed;
Cap.Coefficients = [u0 pqr];

end  % function

function [Cost, PQR] = capCost(W, U0, Sigma)
% Integral of a^2 over the cap, up to the factor EndSpeed^3/Length. Inf if the speed becomes
% negative.

p = Sigma*W - 6 - 6*U0 + 12/W;
q = -3*Sigma*W + 15 + 9*U0 - 24/W;
r = 2*Sigma*W - 8 - 4*U0 + 12/W;

% From rest, p = 0 within rounding is a(0) = 0, so it is set to 0 exactly.
if U0 == 0 && p > -1e-12
  p = max(p, 0);
end  % if
PQR = [p q r];

% v/EndSpeed = u0 + p*s + q*s^2 + r*s^3 must be nonnegative for 0 <= s <= 1.
if minCubic([r q p U0], 1) >= 0
  Cost = (p^2 + 2*p*q + (4*q^2 + 6*p*r)/3 + 3*q*r + 9*r^2/5) / W;
else
  Cost = Inf;
end  % if

end  % function

function [Time, Distance, Speed] = sampleEndCap(Cap, Length, GridStep)
% Points of a cap equally spaced in time, from the end point (s = 0) to the inner knot (s = 1),
% as time, distance, and speed from the end point. There are enough points that consecutive
% points are at most GridStep apart: the distance between them is at most the largest speed
% times the time step.

u0 = Cap.Coefficients(1);
p = Cap.Coefficients(2);
q = Cap.Coefficients(3);
r = Cap.Coefficients(4);

max_speed = -Cap.Speed * minCubic(-[r q p u0], 1);
num_points = max(2, ceil(Cap.Duration * max_speed / GridStep - 1e-9) + 1);
s = linspace(0, 1, num_points);

Time = Cap.Duration * s;
Distance = Cap.Duration * Cap.Speed * (u0*s + p*s.^2/2 + q*s.^3/3 + r*s.^4/4);
% The inner knot is exactly at the length of the segment.
Distance(end) = Length;
Speed = Cap.Speed * (u0 + p*s + q*s.^2 + r*s.^3);
% Both ends have exactly the specified speeds.
Speed([1 end]) = Cap.Speed * [u0, 1];

end  % function

function MinValue = minCubic(Coefficients, Length)
% Minimum of c1*u^3 + c2*u^2 + c3*u + c4 over 0 <= u <= Length.

u = [0, Length, roots(polyder(Coefficients))'];
u = real(u(abs(imag(u)) < eps & real(u) >= 0 & real(u) <= Length));
MinValue = min(polyval(Coefficients, u));

end  % function
