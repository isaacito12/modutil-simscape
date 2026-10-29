function mustBeTextOrNonnegativeNumber(x)

% Copyright 2025-2026 The MathWorks, Inc.

if not(isNonnegativeNumber(x) || isScalarString(x) || isCharRow(x))
  id = "mustBeTextOrNonnegativeNumber:NotTextNorNonnegativeNumber";
  msg = mus2.CodeUtil.i18n("Input must be either a non-negative number, a string, or a char array.");

  throw(MException(id, msg))

end  % if
end  % function

% The checks are local functions, not anonymous functions: code coverage at the MC/DC level
% cannot map the conditions inside an anonymous function and warns ("decision node not found").

function tf = isNonnegativeNumber(v)
tf = isnumeric(v) && isscalar(v) && v >= 0;
end  % function

function tf = isScalarString(v)
tf = isstring(v) && all(size(v) == [1 1]);
end  % function

function tf = isCharRow(v)
tf = ischar(v) && height(v) == 1;
end  % function
