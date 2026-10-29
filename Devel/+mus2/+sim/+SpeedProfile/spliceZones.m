function Result = spliceZones(ZoneTable)
% spliceZones  Join the tables of consecutive zones into one table.
%
%   Result = mus2.sim.SpeedProfile.spliceZones(T1, T2, ...) joins zone tables with the
%   variables XRefined, VRefined, and TDerived (Table1 of buildZoneData). The times are
%   absolute, so they are kept. The position of each zone is shifted so that it starts where
%   the previous zone ends.
%
%   At each joint, the last row of a zone and the first row of the next zone are compared:
%   - Same time and position (up to round-off): the zones are back to back, and the first row
%     of the next zone is removed.
%   - Different times, and both speeds are 0 (up to round-off): the vehicle stops. A row with
%     v = 0 is inserted at the same position, halfway in time, so the stop has three rows at
%     rest and makima interpolation of v(t) stays at 0 during the stop.
%   - Otherwise, both rows are kept.
%
%   See also mus2.sim.SpeedProfile.getTimedProfile, mus2.sim.SpeedProfile.buildZoneData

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

    elseif isNearlyEqual(z_table{zone_k-1}.VRefined(end), 0) ...
        && isNearlyEqual(z_table{zone_k}.VRefined(1), 0)
      % The vehicle rests between the zones. Insert a row at rest halfway in time, so that the
      % stop has three rows with v = 0. With only two, makima on v(t) would not stay at 0
      % during the stop; with three equal speeds in a row, its slopes are 0 at all three.
      mid_row = z_table{zone_k}(1, :);
      mid_row.VRefined = 0;
      mid_row.TDerived = (z_table{zone_k-1}.TDerived(end) + z_table{zone_k}.TDerived(1)) / 2;
      z_table{zone_k} = [mid_row; z_table{zone_k}];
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
