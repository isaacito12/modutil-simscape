function OutputFolder = getTestOutputFolder(Name)
% Get a folder in the system temporary folder for files that tests write.
%
% Tests that write images or other files for visual inspection must not write them
% into the current folder because the test runner makes the folder of the test file
% the current folder, which is under version control.
% Use a different Name for each test class (e.g., mfilename) to keep their files apart.
%
% The folder is created if it does not exist. Files in the folder are kept.
%
% Example
%   save_path = fullfile(mus2.TestUtil.getTestOutputFolder(mfilename), "screenshot-1.png");

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  Name (1,1) string {mustBeNonzeroLengthText, mustBeValidFolderName}
end  % arguments

arguments (Output)
  OutputFolder (1,1) string
end  % arguments

OutputFolder = fullfile(string(tempdir), "mus2_test_output", Name);

if not(isfolder(OutputFolder))
  mkdir(OutputFolder)
end  % if

end  % function

function mustBeValidFolderName(Name)
% The name must be a single folder name, not a path.
if contains(Name, ["/", "\", ".."])
  throw(MException("getTestOutputFolder:InvalidName", "The name must not contain a path separator or ..: %s", Name))
end  % if
end  % function
