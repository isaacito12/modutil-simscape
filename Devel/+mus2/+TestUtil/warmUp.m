function warmUp
% Use the graphics and Simulink features once so that one-time warnings appear before the tests start.
%
% MATLAB displays some warnings at the first use of a feature in a session only. Examples:
%   MATLAB:graphics:HardwareUnavailable  (machine without graphics acceleration hardware)
%   RTW:buildProcess:BadFolderPreferences  (Simulink CacheFolder or CodeGenFolder does not exist)
% If that happens during a test, verifyWarningFree fails for a reason unrelated to the test.
% Calling this function before the tests moves such warnings out of the tests.
% The warnings are displayed here as usual. They are not suppressed.
%
% This function also points the Simulink cache folder and code generation folder to new empty
% folders in the system temporary folder, for this MATLAB session only (the preferences are not
% changed). The tests then never reuse a simulation cache or generated code of an earlier run,
% which could hide or cause problems, and they leave no cache files in the current folder.
% If the folders are already set by an earlier call in the session, they are kept.
%
% Example
%   mus2.TestUtil.warmUp

% Copyright 2026 The MathWorks, Inc.

% Simulink: use new empty cache and code generation folders for this session.
setFreshSimulinkFolders

% Simulink: starts Simulink in this session.
load_system("simulink")

% Graphics: use both the figure types, uifigure (apps) and figure (plots).
UIFigure = uifigure(Visible="off");
cleanup_1 = onCleanup(@() delete(UIFigure));
UIAxes = uiaxes(UIFigure);
plot(UIAxes, 1:3)

Figure = figure(Visible="off");
cleanup_2 = onCleanup(@() delete(Figure));
plot(axes(Figure), 1:3)

drawnow

end  % function

function setFreshSimulinkFolders
% Keep the folders if they are already set by an earlier call in this session.
root = mus2.TestUtil.getTestOutputFolder("simulink-cache");
if startsWith(string(Simulink.fileGenControl("get", "CacheFolder")), root)

  return

end  % if

deleteOldRunFolders(root)

run_folder = fullfile(root, "run-" + string(datetime("now", Format="yyyyMMdd-HHmmss")) + "-" + randi(1e9));
Simulink.fileGenControl("set", ...
  CacheFolder=fullfile(run_folder, "cache"), ...
  CodeGenFolder=fullfile(run_folder, "codegen"), ...
  createDir=true)
end  % function

function deleteOldRunFolders(root)
% Delete the run folders of earlier sessions that are more than one day old.
% The newer ones may be in use by other MATLAB sessions.
folders = dir(fullfile(root, "run-*"));
folders = folders([folders.isdir]);
for k = 1:numel(folders)
  if datetime(folders(k).datenum, ConvertFrom="datenum") < datetime("now") - days(1)

    % Use the output form that returns the status instead of throwing an error.
    % Other MATLAB processes (e.g., parallel test runs) may delete the same folder at the same time,
    % and a folder in use may not be deletable. Neither case must stop the tests.
    [~, ~] = rmdir(fullfile(folders(k).folder, folders(k).name), "s");

  end  % if
end  % for
end  % function
