function TrueOrFalse = needsRegeneration(Destination)
% Check if a test must generate a file under version control again.
%
% The answer is true if this machine may update tracked files
% (see mus2.TestUtil.canUpdateTrackedFiles), so that the test can compare the new content with the file.
% Elsewhere, the answer is true only if the file is missing, which lets the test fail
% with a clear message. An existing file is left as it is.
%
% Example
%   if mus2.TestUtil.needsRegeneration(destination)

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  Destination (1,1) string
end  % arguments

arguments (Output)
  TrueOrFalse (1,1) logical
end  % arguments

TrueOrFalse = mus2.TestUtil.canUpdateTrackedFiles || not(isfile(Destination));

end  % function
