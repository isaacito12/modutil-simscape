function [elevation, profile_data] = rawfindInitialElevation(x_vec, grade_pct_vec, interp_method, left_z, inipos, dx)
% Find initial elevation from road grade profile and initial horizontal position.
%
% This function returns the elevation at the specified initial horizontal position, from
% the exact integral of the road grade (see rawintegrateGrade). Outside the profile, the
% grade is the nearest end value, as in the block. The second output, the refined
% elevation profile, is built only if requested.
%
% The Road Grade Profile Simscape component (RoadGradeProfile.ssc) uses this function
% to initialize the elevation.

% Copyright 2026 The MathWorks, Inc.

% This "raw" function does not use the named arguments (name-value pair) because
% Simscape language in Simscape source files does not support named-arg functions.

arguments (Input)

  % Horizontal distance
  x_vec (1,:) double {mus2.CodeUtil.mustBeStrictAscend} = [-100, 0, 100]

  % Road grade percent
  grade_pct_vec (1,:) double = [ -1 -1 -1 ]

  % Interpolation method, as simscape.enum.interpolation. The Simscape component passes
  % its int32 value, which converts to the enumeration:
  %   int32(simscape.enum.interpolation.linear) == 1
  %   int32(simscape.enum.interpolation.smooth) == 2
  % The member names "linear" and "smooth" convert too.
  % These are defined in the simscape.enum namespace:
  %   matlabroot > toolbox > physmod > simscape > library > m > +simscape > +enum > interpolation.m
  interp_method (1,1) simscape.enum.interpolation = simscape.enum.interpolation.linear

  % Elevation at the left most horizontal position
  left_z (1,1) double = 1

  % Initial horizontal position
  inipos (1,1) double = 0

  % Interpolation interval of the refined profile (second output only).
  % It does not affect the elevation. The default nan is the default of
  % rawbuildElevationProfile: 1/100 of the profile range.
  dx (1,1) double = nan

end  % arguments

arguments (Output)
  elevation (1,1) double
  profile_data (:,3) table
end  % arguments

% The exact integral of the grade, also outside the profile (nearest grade, as in the block).
elevation = mus2.sim.ElevationProfile.rawintegrateGrade(x_vec, grade_pct_vec, interp_method, left_z, inipos);

% The refined profile is built only if requested (dx is used only for it).
if nargout > 1
  profile_data = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade_pct_vec, interp_method, left_z, dx);
end  % if

end  % function
