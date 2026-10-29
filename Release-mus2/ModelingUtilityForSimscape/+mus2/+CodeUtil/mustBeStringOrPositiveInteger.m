function mustBeStringOrPositiveInteger(x)

% Copyright 2023-2026 The MathWorks, Inc.

if not(isPositiveInteger(x) || isScalarString(x))
  id = "mustBeStringOrPositiveInteger:NotStringNorPositiveInteger";
  msg = mus2.CodeUtil.i18n("Input must be a string or a positive integer.");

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
