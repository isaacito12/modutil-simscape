function z = rawintegrateGrade(x_vec, grade_pct_vec, interp_method, left_z, xq)
% Elevation at the query positions, from the exact integral of the road grade.
%
% z(xq) = left_z + integral of grade(x)/100 from x_vec(1) to xq, where grade(x) is the
% interpolation of the road grade profile, as in the Road Grade Profile block
% (RoadGradeProfile.ssc): "linear" or "smooth" (makima) between the points, and
% the nearest end value outside them. So the elevation continues on a straight line
% outside the profile.
%
% The integral of each piece of the piecewise polynomial is computed exactly,
% so the result does not depend on a step size.

% Copyright 2026 The MathWorks, Inc.

% This "raw" function does not use the named arguments (name-value pair) because
% Simscape language in Simscape source files does not support named-arg functions.

arguments (Input)

  % Horizontal distance
  x_vec (1,:) double {mus1.CodeUtil.mustBeStrictAscend} = [-100, 0, 100]

  % Road grade percent
  grade_pct_vec (1,:) double = [-1 -1 -1]

  % Interpolation method (see rawfindInitialElevation for the accepted values)
  interp_method (1,1) simscape.enum.interpolation = simscape.enum.interpolation.linear

  % Elevation at the left most horizontal position
  left_z (1,1) double = 1

  % Query horizontal positions
  xq double = x_vec

end  % arguments

arguments (Output)
  z double
end  % arguments

if interp_method == simscape.enum.interpolation.smooth
  pp = makima(x_vec, grade_pct_vec);
else
  % Linear pieces: slope and value at the left break.
  slopes = diff(grade_pct_vec) ./ diff(x_vec);
  pp = mkpp(x_vec, [slopes(:), reshape(grade_pct_vec(1:end-1), [], 1)]);
end  % if

[breaks, coefs, num_pieces, order] = unmkpp(pp);

% Integral of the pieces from their left breaks to the local positions s (0 <= s <= piece length).
% The coefficients are for the powers order-1, ..., 1, 0 of s, so the integral has the powers order, ..., 1.
powers = order:-1:1;
pieceIntegral = @(pieces, s) sum(coefs(pieces, :) ./ powers .* (s(:) .^ powers), 2);

% Elevation at the breaks.
z_breaks = left_z + [0; cumsum(pieceIntegral((1:num_pieces)', diff(breaks)')) / 100];

z = zeros(size(xq));

% Nearest grade outside the profile: a straight line.
is_left = xq < breaks(1);
z(is_left) = z_breaks(1) + grade_pct_vec(1) / 100 * (xq(is_left) - breaks(1));
is_right = xq > breaks(end);
z(is_right) = z_breaks(end) + grade_pct_vec(end) / 100 * (xq(is_right) - breaks(end));

is_inside = not(is_left | is_right);
x_inside = xq(is_inside);
pieces = discretize(x_inside(:), breaks);
z(is_inside) = z_breaks(pieces) + pieceIntegral(pieces, x_inside(:) - breaks(pieces)') / 100;

end  % function
