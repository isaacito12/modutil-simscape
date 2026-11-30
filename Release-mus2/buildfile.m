function plan = buildfile
% Define tasks for the buildtool to check code and run tests.
%   buildtool -verbosity Verbose Test
%   buildtool -buildFile Release/buildfile.m -verbosity Verbose Test

% Overview of MATLAB Build Tool
% https://www.mathworks.com/help/matlab/matlab_prog/overview-of-matlab-build-tool.html
%
% Run Build from Toolstrip
% https://www.mathworks.com/help/matlab/matlab_prog/run-build-from-toolstrip.html
%
% matlab.buildtool.tasks.TestTask Class
% "SupportingFiles" property is supported from R2025a.
% https://www.mathworks.com/help/releases/R2026a/matlab/ref/matlab.buildtool.tasks.testtask-class.html

% This file is maintained by hand in the Release folder (copyAll does not overwrite it).
% It is OK to edit it directly when necessary, e.g., when a sample model is renamed.

% Copyright 2023-2026 The MathWorks, Inc.

plan = buildplan(localfunctions);

plan.DefaultTasks = "CodeIssues";

plan("CodeIssues") = matlab.buildtool.tasks.CodeIssuesTask( ...
  ... The "DisplayRelease" plan is defined by the DisplayReleaseTask local function.
  Dependencies = "DisplayRelease", ...
  ...
  WarningThreshold = Inf, ...
  ...
  SourceFiles = ["**/*.m", "**/*.mlx"], ...
  Results = "code-issues.sarif" );

plan("Test") = matlab.buildtool.tasks.TestTask( ...
  Dependencies = ["DisplayRelease", "WarmUp"], ...
  ...
  SourceFiles = ["**/*.m", "**/*.mlx"], ...
  TestResults = "test-result/test-result.xml", ...
  CodeCoverageResults = "test-result/code-coverage.xml" );

end  % function

function DisplayReleaseTask(~)
disp(datetime("now", TimeZone="UTC", Format="uuuu-MM-dd HH:mm:ss"))
disp(matlabRelease)
% Stop here when the MATLAB release is not the one expected by this branch.
mus2.TestUtil.checkMatlabRelease
end  % function

function WarmUpTask(~)
% This function is available as "WarmUp" for the build plan.
%
% Use the graphics and Simulink features once before the tests start so that one-time warnings of
% the machine (e.g., no graphics acceleration) do not appear in the middle of a test.
mus2.TestUtil.warmUp
end  % function
