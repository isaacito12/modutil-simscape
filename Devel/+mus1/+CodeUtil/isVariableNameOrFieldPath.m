function tf = isVariableNameOrFieldPath(Name)
% Return true if Name is a variable name or a field path such as "Params.Motor.MaxTorque".
%
% Use this function before evaluating a name, for example with evalin("base", ...), so that only
% a variable or its fields are accessed and no other code runs. Each part between the dots must be
% a valid MATLAB variable name (isvarname): it starts with a letter, contains only letters, digits,
% and underscores, is not a keyword, and is not longer than namelengthmax.
%
% Name can be a string scalar or a character vector. For any other input, the result is false.
%
%   mus1.CodeUtil.isVariableNameOrFieldPath("SpeedParams")         % true
%   mus1.CodeUtil.isVariableNameOrFieldPath("Params.Speed")        % true
%   mus1.CodeUtil.isVariableNameOrFieldPath("disp(1)")             % false
%   mus1.CodeUtil.isVariableNameOrFieldPath("Params.Speed; x = 1") % false
%
%   See also isvarname, namelengthmax

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  Name
end  % arguments

arguments (Output)
  tf (1,1) logical
end  % arguments

if not((isstring(Name) && isscalar(Name) && not(ismissing(Name))) || (ischar(Name) && (isrow(Name) || isempty(Name))))
  tf = false;

  return

end  % if

parts = split(string(Name), ".");
tf = all(arrayfun(@isvarname, parts));

end  % function
