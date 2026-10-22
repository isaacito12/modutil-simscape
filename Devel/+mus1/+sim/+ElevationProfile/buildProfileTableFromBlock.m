function ResultTable = buildProfileTableFromBlock(BlockPath, NameValuePair)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  BlockPath (1,1) string = ""

  % Interpolation interval to build refined data
  NameValuePair.InterpolationInterval (1,1) simscape.Value {mus1.CodeUtil.mustBeSimscapeValuePositiveOrNan} ...
    = simscape.Value(nan)

end  % arguments

arguments (Output)
  ResultTable table
end  % arguments

errorID = "buildProfileTableFromBlock:";

if BlockPath == ""
  id = errorID + "InvalidBlockPath";
  msg = mus1.CodeUtil.i18n("Block path must be specified.");

  throw(MException(id, msg))

end  % if

% !todo: check strict ascend
% Avoid using the "value@param_name" format with get_param to get the evaluated value
% because it causes the model update, which can be slow.
base_x_vec_value = mus1.ModelUtil.getDoubleValueFromBlockParameter(BlockPath, "x_vector");
base_x_vec_unit = get_param(BlockPath, "x_vector_unit");
base_x_vec_ssc = simscape.Value(base_x_vec_value, base_x_vec_unit);

base_grade_pct_vec = mus1.ModelUtil.getDoubleValueFromBlockParameter(BlockPath, "grade_vector");

% The dialog value is an expression, e.g. "simscape.enum.interpolation.smooth", 2, or a variable.
interp_method = simscape.enum.interpolation( ...
  mus1.ModelUtil.getDoubleValueFromBlockParameter(BlockPath, "profile_interp_method"));

left_z_value = mus1.ModelUtil.getDoubleValueFromBlockParameter(BlockPath, "left_elevation");
left_z_unit = get_param(BlockPath, "left_elevation_unit");
left_z_ssc = simscape.Value(left_z_value, left_z_unit);

inipos_value = mus1.ModelUtil.getDoubleValueFromBlockParameter(BlockPath, "initial_position");
inipos_unit = get_param(BlockPath, "initial_position_unit");

if isnan(NameValuePair.InterpolationInterval)
  dx = nan;
else
  dx = value(NameValuePair.InterpolationInterval, "m");
end

% rawbuildElevationProfile takes values as double.
% Make sure to use the same unit of length in the relevant arguments.
refined_data_m = mus1.sim.ElevationProfile.rawbuildElevationProfile( ...
  value(base_x_vec_ssc, "m"), ...
  base_grade_pct_vec, ...
  interp_method, ...
  value(left_z_ssc, "m"), ...
  dx );

% Build columns for horizontal distance and elevation using
% the unit of length specified in the block, rather than meters.
ResultTable = table( ...
  convert(simscape.Value(refined_data_m.x, "m"), base_x_vec_unit), ...
  convert(simscape.Value(refined_data_m.z, "m"), left_z_unit), ...
  refined_data_m.grade, ...
  VariableNames=["HorizontalDistance", "Elevation", "GradePercent"] );

custom_props = [
  "HorizontalDistance_value"
  "HorizontalDistance_unit"
  "RoadGradePercent"
  "InterpolationMethod"
  "LeftElevation_value"
  "LeftElevation_unit"
  "InitialHorizontalPosition_value"
  "InitialHorizontalPosition_unit"
  "InterpolationInterval"
  ];

ResultTable = addprop(ResultTable, custom_props, repmat("table", 1, numel(custom_props)));
ResultTable.Properties.CustomProperties.HorizontalDistance_value = base_x_vec_value;
ResultTable.Properties.CustomProperties.HorizontalDistance_unit = base_x_vec_unit;
ResultTable.Properties.CustomProperties.RoadGradePercent = base_grade_pct_vec;
ResultTable.Properties.CustomProperties.InterpolationMethod = interp_method;
ResultTable.Properties.CustomProperties.LeftElevation_value = left_z_value;
ResultTable.Properties.CustomProperties.LeftElevation_unit = left_z_unit;
ResultTable.Properties.CustomProperties.InitialHorizontalPosition_value = inipos_value;
ResultTable.Properties.CustomProperties.InitialHorizontalPosition_unit = inipos_unit;
ResultTable.Properties.CustomProperties.InterpolationInterval = dx;

end  % function
