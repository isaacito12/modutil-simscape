function checkMatlabRelease(NameValuePair)
% Check that the current MATLAB session is a MATLAB release expected by this branch.
%
% The tests of a branch run only in the MATLAB releases that the branch supports, because
% Simulink models cannot be opened in an older release than the release that saved them, and
% because results can differ between releases. This function stops the test run early with
% a clear message when another MATLAB release is used.
%
% The expected release(s) of this branch are the default value of ExpectedRelease below.
% It is the only line that differs between the branches. The current release must be
% one of the expected releases.
%
% To run with another release on purpose (e.g., to try a newer development build), set the
% environment variable MUS_ALLOW_OTHER_MATLAB_RELEASE to 1. Then a mismatch displays a
% warning instead of an error.
%
% Example
%   mus2.TestUtil.checkMatlabRelease
%   mus2.TestUtil.checkMatlabRelease(ExpectedRelease=["R2026a", "R2026b"])

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  % Branch R2026a-devel expects R2026a.
  NameValuePair.ExpectedRelease (1,:) string {mustBeNonempty} = "R2026a"
end  % arguments

errorID = "checkMatlabRelease:";

current_release = string(matlabRelease().Release);

if any(current_release == NameValuePair.ExpectedRelease)

  return

end  % if

expected_text = join(NameValuePair.ExpectedRelease, " or ");

message = "This branch expects MATLAB " + expected_text + ", but this is MATLAB " ...
  + current_release + " (Update " + matlabRelease().Update + "). Start MATLAB " ...
  + expected_text + ", or set the environment variable " ...
  + "MUS_ALLOW_OTHER_MATLAB_RELEASE to 1 to continue anyway.";

if getenv("MUS_ALLOW_OTHER_MATLAB_RELEASE") == "1"
  warning(errorID + "OtherRelease", "%s", message)

else
  error(errorID + "OtherRelease", "%s", message)

end  % if

end  % function
