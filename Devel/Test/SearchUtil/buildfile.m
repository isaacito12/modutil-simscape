function plan = buildfile
% Define tasks for the buildtool to check code and run tests.

% Start the Test task with options as needed.
%{
buildtool -verbosity Verbose Test
buildtool -buildFile Test/SearchUtil/buildfile.m -verbosity Verbose Test
%}
%
% Overview of MATLAB Build Tool
% https://www.mathworks.com/help/matlab/matlab_prog/overview-of-matlab-build-tool.html
%
% matlab.buildtool.tasks.TestTask Class
% https://www.mathworks.com/help/matlab/ref/matlab.buildtool.tasks.testtask-class.html
%
% Run Build from Toolstrip
% https://www.mathworks.com/help/matlab/matlab_prog/run-build-from-toolstrip.html

% Copyright 2024-2026 The MathWorks, Inc.

% Create a build plan.
% https://www.mathworks.com/help/matlab/ref/buildplan.html
plan = buildplan;

plan.DefaultTasks = "CodeIssues";

plan("CodeIssues") = matlab.buildtool.tasks.CodeIssuesTask( ...
  WarningThreshold = Inf, ...
  SourceFiles = ["**/*.m", "**/*.mlx"], ...
  Results = [ ...
  "test-result/code-issues.mat"
  "test-result/code-issues.sarif"
  ]);

plan("Test") = matlab.buildtool.tasks.TestTask( ...
  Dependencies = "CodeIssues", ...
  SourceFiles = ["**/*.m", "**/*.mlx"], ...
  TestResults = [ ...
  "test-result/test-result.pdf"
  "test-result/test-result.xml"
  ], ...
  CodeCoverageResults = [ ...
  "test-result/code-coverage.html"
  "test-result/code-coverage.xml"
  ] );

end  % function
