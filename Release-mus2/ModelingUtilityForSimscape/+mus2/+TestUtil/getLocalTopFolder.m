function TopFolder = getLocalTopFolder(options)
% Get the pattern of folders that are treated as "local".
%
% Some tests (e.g., screenshot comparison) run only when the current folder is
% under one of these folders. Use mus2.TestUtil.isNonLocal to check the current folder.
%
% To change which folders are treated as "local", edit the default values of
% WindowsFolders and LinuxFolders below.
%
% Example
%   mus2.TestUtil.getLocalTopFolder
%   mus2.TestUtil.getLocalTopFolder(LinuxFolders=["/data/work", "/local-ssd"])

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  % Top folders on Windows. Case-insensitive match.
  options.WindowsFolders (1,:) string = "C:\local"
  % Top folders on Linux and macOS. Case-sensitive match.
  options.LinuxFolders (1,:) string = "/local-ssd"
end  % arguments

arguments (Output)
  TopFolder (1,1) pattern
end  % arguments

if ispc
  folders = options.WindowsFolders;
else
  folders = options.LinuxFolders;
end  % if

% Remove trailing file separators so that "/local-ssd/" and "/local-ssd" are equivalent.
folders = regexprep(folders, "[/\\]+$", "");
folders = folders(strlength(folders) > 0);

if isempty(folders)
  % No folder is treated as local. This pattern never matches.
  TopFolder = "dummy" + textBoundary("start") + "dummy";

  return

end  % if

% Combine the folders as alternatives (the "or" of patterns).
TopFolder = pattern(folders(1));
for k = 2:numel(folders)
  TopFolder = TopFolder | folders(k);
end  % for

% The folder name must end at a file separator or at the end of the path.
% Without this, "/local-ssd" would also match "/local-ssd2".
TopFolder = TopFolder + (filesep | textBoundary("end"));

end  % function
