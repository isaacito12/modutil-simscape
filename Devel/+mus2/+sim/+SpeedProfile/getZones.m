function Result = getZones(NameValuePair)
% Split a speed profile into contiguous zones separated by zero-speed points.
%
% Each interior zero-speed sample becomes a shared boundary between the two zones
% it separates. Zero-speed samples that fall at the start or end of the profile
% are included in the first or last zone and do not create extra zones.
% Contiguous runs of interior zeros each contribute one zone boundary per sample.
% A sample counts as zero if |v| < ZeroSpeedThreshold, and it is set to exactly 0 in the output.
%
% Inputs (name-value pair arguments)
%   HorizontalPosition ... 1×N strictly ascending double. x coordinates
%   SpeedProfile ... 1×N double. Speed at each x
%   ZeroSpeedThreshold ... Scalar positive double. |v| < threshold → v=0
%
% Output
%   Result.NumZones ... Scalar. number of zones
%   Result.ZonedX ... 1×K cell. x coordinates for each zone (K = NumZones)
%   Result.ZonedV ... 1×K cell. Speed values for each zone (K = NumZones)
%
% Adjacent zones share their common boundary sample.
% Example: ZonedX{k}(end) == ZonedX{k+1}(1) for all k.

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  NameValuePair.HorizontalPosition (1,:) double {mus2.CodeUtil.mustBeStrictAscend} = [0 1 2]
  NameValuePair.SpeedProfile (1,:) double = [0 0 0]
  NameValuePair.ZeroSpeedThreshold (1,1) double {mustBePositive} = 1e-6
end  % arguments

arguments (Output)
  Result struct
end  % arguments

% ---
% !todo: error check

x_vec = NameValuePair.HorizontalPosition;

v_vec = NameValuePair.SpeedProfile;

v_threshold = NameValuePair.ZeroSpeedThreshold;

%% Split data into zones using v=0 positions as boundaries.

% Find x where v=0.
v0_indices = find(abs(v_vec) < v_threshold);
num_v0 = numel(v0_indices);

% These samples are at rest, so set them to exactly 0. Otherwise, round-off such as -1e-17
% would stay in the zones and be rejected as a negative speed.
v_vec(v0_indices) = 0;

% Number of zones between v=0 positions.
if (num_v0 == 0)
  num_zones = 1;
elseif num_v0 == 1
  if (abs(v_vec(1)) < v_threshold) || (abs(v_vec(end)) < v_threshold)
    num_zones = 1;
  else
    num_zones = 2;
  end  % if
else
  % v=0 at two or more positions.
  % Find contiguous runs within v0_indices.
  d = [Inf, diff(v0_indices), Inf];      % n+1 sentinels
  run_start_pos = find(d(1:end-1) > 1);  % index into v0_indices of each run's first element
  run_end_pos   = find(d(2:end)   > 1);  % index into v0_indices of each run's last element

  n_boundary = 0;
  for k = 1 : numel(run_start_pos)
    run_first = v0_indices(run_start_pos(k));
    run_last  = v0_indices(run_end_pos(k));
    if (run_first == 1) || (run_last == length(v_vec))
      % Run touches a profile boundary — count each interior element individually.
      run_members = v0_indices(run_start_pos(k) : run_end_pos(k));
      n_boundary = n_boundary + sum((run_members ~= 1) & (run_members ~= length(v_vec)));
    else
      % Isolated run — every zero is a zone boundary.
      n_boundary = n_boundary + (run_end_pos(k) - run_start_pos(k) + 1);
    end  % if
  end  % for
  num_zones = n_boundary + 1;
end  % if

if num_zones == 1
  zone = 1;
  x_zoned{zone} = x_vec;
  v_zoned{zone} = v_vec;

elseif num_zones == 2
  x_zoned = cell(1, num_zones);
  v_zoned = cell(1, num_zones);
  bnd = v0_indices( (v0_indices ~= 1) & (v0_indices ~= length(v_vec)) );
  x_zoned{1} = x_vec( 1 : bnd(1) );
  v_zoned{1} = v_vec( 1 : bnd(1) );
  x_zoned{2} = x_vec( bnd(1) : length(x_vec) );
  v_zoned{2} = v_vec( bnd(1) : length(v_vec) );

else
  % There are 3 or more zones.
  x_zoned = cell(1, num_zones);
  v_zoned = cell(1, num_zones);
  bnd = v0_indices( (v0_indices ~= 1) & (v0_indices ~= length(v_vec)) );
  x_zoned{1} = x_vec(1 : bnd(1));
  v_zoned{1} = v_vec(1 : bnd(1));
  for zone = 2 : num_zones-1
    x_zoned{zone} = x_vec(bnd(zone-1) : bnd(zone));
    v_zoned{zone} = v_vec(bnd(zone-1) : bnd(zone));
  end  % for
  x_zoned{num_zones} = x_vec(bnd(end) : length(x_vec));
  v_zoned{num_zones} = v_vec(bnd(end) : length(v_vec));
end  % if

Result.NumZones = num_zones;
Result.ZonedX = x_zoned;
Result.ZonedV = v_zoned;

end  % function
