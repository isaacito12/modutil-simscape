function TrueOrFalse = isEditorAvailable
% Check if the MATLAB Editor is available in the current MATLAB session.
%
% The Editor is not available when MATLAB is started with -batch (e.g., in CI),
% or in any other session without the desktop.
%
% Example
%   mus2.TestUtil.isEditorAvailable

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  TrueOrFalse (1,1) logical
end  % arguments

if batchStartupOptionUsed
  TrueOrFalse = false;

  return

end  % if

try
  matlab.desktop.editor.getActive;
  TrueOrFalse = true;
catch ME
  if ME.identifier == "MATLAB:Editor:Document:NotAvailable"
    TrueOrFalse = false;
  else
    rethrow(ME)
  end  % if
end  % try

end  % function
