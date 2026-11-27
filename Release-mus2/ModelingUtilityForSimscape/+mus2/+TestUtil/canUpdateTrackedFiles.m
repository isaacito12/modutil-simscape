function TrueOrFalse = canUpdateTrackedFiles
% Check if the tests on this machine may update the files under version control.
%
% Some tests regenerate screenshots and documents under version control (e.g., the up-to-date tests).
% The images are made on Windows, where the screen scaling differs from other platforms. Their size
% differs on Linux, so regenerating them there would replace them with images of a different size.
% Therefore, only Windows updates these files by default.
% To update them on another platform on purpose, set the environment variable
% MUS2_UPDATE_TRACKED_FILES to "1" before starting MATLAB.
%
% Example
%   mus2.TestUtil.canUpdateTrackedFiles

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  TrueOrFalse (1,1) logical
end  % arguments

TrueOrFalse = ispc || string(getenv("MUS2_UPDATE_TRACKED_FILES")) == "1";

end  % function
