function mustBeTextOrPositiveNumber(x)
% Validate that the argument is either a text or a positive integer.

% Copyright 2023-2026 The MathWorks, Inc.

% One intended use case of this validator is for the ColumnWidth property of uigridlayout,
% for example, {'fit', 200, '2x', '1x'}.

if not(isPositiveNumber(x) || isScalarString(x) || isCharRow(x))
  id = "mustBeTextOrPositiveNumber:NotTextNorPositiveNumber";
  msg = mus2.CodeUtil.i18n("Input must be either a positive number, a string, or a char array.");

  throw(MException(id, msg))

end  % if
end  % function

% The checks are local functions, not anonymous functions: code coverage at the MC/DC level
% cannot map the conditions inside an anonymous function and warns ("decision node not found").

function tf = isPositiveNumber(v)
tf = isnumeric(v) && isscalar(v) && v > 0;
end  % function

function tf = isScalarString(v)
tf = isstring(v) && all(size(v) == [1 1]);
end  % function

function tf = isCharRow(v)
tf = ischar(v) && height(v) == 1;
end  % function
