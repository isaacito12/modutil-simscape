function Result = spliceZones(ZoneTable)

% Copyright 2026 The MathWorks, Inc.

% Validate Name-Value Arguments > Using Repeating and Name-Value Arguments
% https://www.mathworks.com/help/matlab/matlab_prog/validate-name-value-arguments.html
%
% Validate Repeating Arguments
% https://www.mathworks.com/help/matlab/matlab_prog/validate-repeating-arguments.html

arguments (Input, Repeating)
  ZoneTable (:,3) table
end  % arguments

arguments (Output)
  Result (:,3) table
end  % arguments

% !todo: validate input arguments

% The zone tables have absolute times (see the ZoneTiming option of buildZoneData),
% so only the position x is shifted here.

z_table = ZoneTable;

num_zones = numel(ZoneTable);

prev_x_end = ZoneTable{1}.XRefined(end);

if num_zones > 1
  for zone_k = 2 : num_zones

    z_table{zone_k}.XRefined = z_table{zone_k}.XRefined - z_table{zone_k}.XRefined(1) + prev_x_end;

    if isNearlyEqual(z_table{zone_k}.TDerived(1), z_table{zone_k-1}.TDerived(end)) ...
        && isNearlyEqual(z_table{zone_k}.XRefined(1), z_table{zone_k-1}.XRefined(end))
      % If the last row of the previous zone table and the first row of the current zone table
      % have the same time t and position x (up to round-off), remove the first row of the current table.
      z_table{zone_k} = z_table{zone_k}(2:end, :);
    end  % if

    prev_x_end = z_table{zone_k}.XRefined(end);
  end  % for
end  % if

Result = vertcat(z_table{:});

end  % function

function tf = isNearlyEqual(a, b)
% True if a and b differ only by round-off. The tolerance is relative for large values
% and absolute (1e-12) for values smaller than 1.
tf = abs(a - b) <= 1e-12 * max(1, max(abs(a), abs(b)));
end  % function
