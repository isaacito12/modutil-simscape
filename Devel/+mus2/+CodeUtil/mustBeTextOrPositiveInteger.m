function mustBeTextOrPositiveInteger(x)

% Copyright 2023-2026 The MathWorks, Inc.

if not(isPositiveInteger(x) || isScalarString(x) || isCharRow(x))
  id = "mustBeTextOrPositiveInteger:NotTextNorPositiveInteger";
  msg = mus2.CodeUtil.i18n("Input must be either a positive integer, a string, or a char array.");

  throw(MException(id, msg))

end  % if
end  % function

% The checks are local functions, not anonymous functions: code coverage at the MC/DC level
% cannot map the conditions inside an anonymous function and warns ("decision node not found").

function tf = isPositiveInteger(v)
tf = isnumeric(v) && isscalar(v) && round(v) == v && v > 0;
end  % function

function tf = isScalarString(v)
tf = isstring(v) && all(size(v) == [1 1]);
end  % function

function tf = isCharRow(v)
tf = ischar(v) && height(v) == 1;
end  % function
