function Updated = updateFileIfDifferent(Generated, Destination, NameValuePair)
% Copy a generated file over a file under version control only if the content differs.
%
% Generated is the newly generated file. Destination is the file under version control.
% The Destination file is changed only if this machine may update tracked files
% (see mus2.TestUtil.canUpdateTrackedFiles) and the Destination file is missing or
% its content differs from the Generated file (see mus2.TestUtil.isSameContent).
% Otherwise, the Destination file is left as it is, including its modification time.
%
% This function returns true if the Destination file was written.
%
% Example
%   mus2.TestUtil.updateFileIfDifferent("tmp/new.png", "media/screenshot.png")

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  Generated (1,1) string {mustBeFile}
  Destination (1,1) string
  NameValuePair.AllowUpdate (1,1) logical = mus2.TestUtil.canUpdateTrackedFiles
end  % arguments

arguments (Output)
  Updated (1,1) logical
end  % arguments

Updated = false;

if not(NameValuePair.AllowUpdate)
  disp("Not updating on this platform: " + Destination)

  return

end  % if

if isfile(Destination) && mus2.TestUtil.isSameContent(Generated, Destination)
  disp("Up to date (same content): " + Destination)

  return

end  % if

[~, ~] = mkdir(fileparts(Destination));  % Assign return values to suppress warning.
copyfile(Generated, Destination, "f")
Updated = true;
disp("Updated: " + Destination)

end  % function
