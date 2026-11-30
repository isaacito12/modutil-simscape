function checkMatlabRelease(NameValuePair)
% Check that the current MATLAB session is the MATLAB release expected by this branch.
%
% The tests of a branch run only in one MATLAB release, because Simulink models cannot be
% opened in an older release than the release that saved them, and because results can differ
% between releases. This function stops the test run early with a clear message
% when the wrong MATLAB release is used.
%
% The expected release of this branch is the default value of ExpectedRelease below.
% It is the only line to change when a branch moves to another release.
%
% To run with another release on purpose (e.g., to try a newer development build), set the
% environment variable MUS_ALLOW_OTHER_MATLAB_RELEASE to 1. Then a mismatch displays a
% warning instead of an error.
%
% Example
%   mus2.TestUtil.checkMatlabRelease
%   mus2.TestUtil.checkMatlabRelease(ExpectedRelease="R2026a")

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  % Branch R2026a-devel expects R2026a.
  NameValuePair.ExpectedRelease (1,1) string = "R2026a"
end  % arguments

errorID = "checkMatlabRelease:";

current_release = string(matlabRelease().Release);

if current_release == NameValuePair.ExpectedRelease

  return

end  % if

message = "This branch expects MATLAB " + NameValuePair.ExpectedRelease + ", but this is MATLAB " ...
  + current_release + " (Update " + matlabRelease().Update + "). Start MATLAB " ...
  + NameValuePair.ExpectedRelease + ", or set the environment variable " ...
  + "MUS_ALLOW_OTHER_MATLAB_RELEASE to 1 to continue anyway.";

if getenv("MUS_ALLOW_OTHER_MATLAB_RELEASE") == "1"
  warning(errorID + "OtherRelease", "%s", message)

else
  error(errorID + "OtherRelease", "%s", message)

end  % if

end  % function
