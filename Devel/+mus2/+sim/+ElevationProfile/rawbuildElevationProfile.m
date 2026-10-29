function result = rawbuildElevationProfile(x_vec, grade_pct_vec, interp_method, left_z, dx)
% Build a table of refined elevation profile from road grade profile base data.
%
% The refined points are equally spaced, at most dx apart, and include both ends of
% the profile. The elevation is the exact integral of the grade (see rawintegrateGrade),
% so it does not depend on dx and agrees with the Road Grade Profile block.

% Copyright 2026 The MathWorks, Inc.

% This "raw" function does not use the named arguments (name-value pair) because
% Simscape language in Simscape source files does not support named-arg functions.

arguments (Input)

  % Horizontal distance. Unrefined base data.
  x_vec (1,:) double {mus2.CodeUtil.mustBeStrictAscend} = [ -100, 0, 100 ]

  % Road grade percent. Unrefined base data.
  grade_pct_vec (1,:) double = [ -1 -1 -1 ]

  % Interpolation method (see rawfindInitialElevation for the accepted values)
  interp_method (1,1) simscape.enum.interpolation = simscape.enum.interpolation.linear

  % Elevation at the left most horizontal position
  left_z (1,1) double = 1

  % Interpolation interval: positive and finite, or nan.
  % nan (default) is 1/100 of the profile range, so the profile has 101 points.
  dx (1,1) double = nan

end  % arguments

arguments (Output)
  result (:,3) table
end  % arguments

errorID = "rawbuildElevationProfile:";

if numel(x_vec) <= 2
  id = errorID + "InvalidHorizontalDistance";
  msg = mus2.CodeUtil.i18n("Horizontal distance needs at least 3 elements.");

  throw(MException(id, msg))

end  % if

if numel(grade_pct_vec) <= 2
  id = errorID + "InvalidRoadGradePercent";
  msg = mus2.CodeUtil.i18n("Road grade needs at least 3 elements.");

  throw(MException(id, msg))

end  % if
if numel(x_vec) ~= numel(grade_pct_vec)
  id = errorID + "VectorLengthMismatch";
  msg = mus2.CodeUtil.i18n("Horizontal distance and road grade must be the same length.");

  throw(MException(id, msg))

end  % if

if isnan(dx)
  dx = (x_vec(end) - x_vec(1)) / 100;
elseif not(dx > 0 && isfinite(dx))
  id = errorID + "InvalidInterpolationInterval";
  msg = mus2.CodeUtil.i18n("Interpolation interval must be positive and finite, or nan.");

  throw(MException(id, msg))

end  % if

% Refined horizontal distance: equally spaced, at most dx apart, and always including both ends.
% The small tolerance keeps round-off from adding a point, e.g. 100/0.1 = 1000.0000000000001.
num_points = ceil((x_vec(end) - x_vec(1)) / dx - 1e-9) + 1;
refined_x_vec = linspace(x_vec(1), x_vec(end), num_points);

% The refined points are inside the profile, so no extrapolation is needed.
if interp_method == simscape.enum.interpolation.smooth
  refined_grade_pct_vec = interp1(x_vec, grade_pct_vec, refined_x_vec, "makima");
else
  refined_grade_pct_vec = interp1(x_vec, grade_pct_vec, refined_x_vec, "linear");
end  % if

% Refined elevation, from the exact integral of the grade (independent of dx).
z = mus2.sim.ElevationProfile.rawintegrateGrade(x_vec, grade_pct_vec, interp_method, left_z, refined_x_vec);

result = table(refined_x_vec', z', refined_grade_pct_vec', VariableNames=["x", "z", "grade"]);

end  % function
