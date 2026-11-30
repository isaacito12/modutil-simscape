function plan = buildfile
% Define tasks for the buildtool to check code and run tests.

% If the Devel folder is the current folder, start tests as follows.
%   buildtool -verbosity Verbose Test
%
% Overview of MATLAB Build Tool
% https://www.mathworks.com/help/matlab/matlab_prog/overview-of-matlab-build-tool.html
%
% matlab.buildtool.tasks.TestTask Class
% https://www.mathworks.com/help/releases/R2026a/matlab/ref/matlab.buildtool.tasks.testtask-class.html
%
% Run Build from Toolstrip
% https://www.mathworks.com/help/matlab/matlab_prog/run-build-from-toolstrip.html

% Copyright 2023-2026 The MathWorks, Inc.

collection = matlab.buildtool.io.FileCollection.fromPaths(["**/*.m", "**/*.mlx"]);
collection = select(collection, @(x) not(contains(x, "buildfile" )));
collection = select(collection, @(x) not(contains(x, "markdown" + ("/"|"\") )));
collection = select(collection, @(x) not(contains(x, "ForTesting" + ("/"|"\") )));
collection = select(collection, @(x) not(contains(x, "sample folder" + ("/"|"\") )));
collection = select(collection, @(x) not(contains(x, "resources" + ("/"|"\") )));

% Passing the handles of local functions to buildplan makes them available as build tasks.
plan = buildplan(localfunctions);

plan.DefaultTasks = "CodeIssues";

plan("CodeIssues") = matlab.buildtool.tasks.CodeIssuesTask( ...
  ... The "DisplayRelease" plan is defined by the DisplayReleaseTask local function.
  Dependencies = ["SetupPaths", "DisplayRelease", "CleanupRefsub"], ...
  ...
  WarningThreshold = Inf, ...
  ...
  SourceFiles = collection.paths, ...
  Results = [
  "test-result/code-issues.mat"
  "test-result/code-issues.sarif"
  ]);

plan("Test") = matlab.buildtool.tasks.TestTask( ...
  Dependencies = ["SetupPaths", "DisplayRelease", "CleanupRefsub", "WarmUp"], ...
  ...
  SourceFiles = collection.paths, ...
  TestResults = [
  "test-result/test-result.pdf"
  "test-result/test-result.xml"
  ], ...
  CodeCoverageResults = [
  "test-result/code-coverage.html"
  "test-result/code-coverage.xml"
  ] );

% Tasks to run the tests in smaller portions. They are useful when some tests are slow
% (e.g., app rendering in a development build of MATLAB) or need a working graphics display.
% Each task writes its own test result file and does not measure the code coverage.
% Run, e.g.,
%   buildtool -verbosity Verbose TestFast
%   buildtool -verbosity Verbose TestLiveScriptExport
%   buildtool -verbosity Verbose TestUI_AppUtil
%   buildtool -verbosity Verbose TestUpToDate
% Use "buildtool -tasks" to list the tasks.
%
% TestFast: all the "unittest_*" test classes except the ones of TestLiveScriptExport.
% TestLiveScriptExport: tests that run the Live Editor to export live scripts. These tests wait for
%   a long time and fail when the Live Editor cannot start, so they are kept apart from TestFast.
% TestUI_<area>: "uitest_*" and "uiTest_*" test classes, one task per area (a folder under Test,
%   or a top-level folder such as AppsForModeling). Run the tasks in separate MATLAB sessions
%   (processes) to run them in parallel.
% TestUpToDate: "uiUptodateTest_*" and "uptodateTest_*" test classes (screenshots and documents).
common_dependencies = ["SetupPaths", "DisplayRelease", "CleanupRefsub", "WarmUp"];

unit_files = findTestFiles("unit");
[~, unit_names] = fileparts(unit_files);
is_export = ismember(unit_names, ["unittest_exportToMarkdown", "unittest_generateMarkdownsFromLiveScripts"]);
plan("TestFast") = matlab.buildtool.tasks.TestTask(unit_files(not(is_export)), ...
  Description = "Run the unit tests (unittest_*) except the live script export tests", ...
  Dependencies = common_dependencies, ...
  TestResults = "test-result/TestFast.xml");
plan("TestLiveScriptExport") = matlab.buildtool.tasks.TestTask(unit_files(is_export), ...
  Description = "Run the tests that export live scripts with the Live Editor", ...
  Dependencies = common_dependencies, ...
  TestResults = "test-result/TestLiveScriptExport.xml");

ui_files = findTestFiles("ui");
areas = getTestArea(ui_files);
for area = unique(areas)'
  plan("TestUI_" + area) = matlab.buildtool.tasks.TestTask(ui_files(areas == area), ...
    Description = "Run the UI tests (uitest_*) of " + area, ...
    Dependencies = common_dependencies, ...
    TestResults = "test-result/TestUI_" + area + ".xml");
end  % for

plan("TestUpToDate") = matlab.buildtool.tasks.TestTask(findTestFiles("uptodate"), ...
  Description = "Run the up-to-date tests (screenshots and documents)", ...
  Dependencies = common_dependencies, ...
  TestResults = "test-result/TestUpToDate.xml");

end  % function

function files = findTestFiles(Kind)
% Find the test class files of the kind under the current folder (the Devel folder).
% The file name prefix tells the kind of the test (see the test naming convention).
% The prefix is case sensitive on purpose: "AppTest_*" files are not tests.
switch Kind
  case "unit"
    prefix = "unittest_";
  case "ui"
    prefix = ["uitest_", "uiTest_"];
  case "uptodate"
    prefix = ["uiUptodateTest_", "uptodateTest_", "uptodatetest_"];
end  % switch
found = dir(fullfile(pwd, "**", "*.m"));
full = string(fullfile({found.folder}, {found.name}))';
excluded = contains(strrep(full, "\", "/"), "/" + ["Notes", "sample folder", "ForTesting", "markdown"] + "/");
is_kind = startsWith(string({found.name})', prefix);
files = sort(full(is_kind & not(excluded)));
end  % local function

function areas = getTestArea(Files)
% Get the area name of test files: the folder under Test (e.g., "AppUtil"), or
% the top-level folder (e.g., "AppsForModeling") when the file is not under Test.
relative = strrep(extractAfter(Files, strlength(pwd) + 1), "\", "/");
areas = strings(size(relative));
for k = 1:numel(relative)
  parts = split(relative(k), "/");
  areas(k) = parts(1);
  if areas(k) == "Test"
    areas(k) = parts(2);
  end  % if
end  % for
end  % local function

function SetupPathsTask(~)
% This function is available as "SetupPaths" for the build plan.
setup_paths
end  % local function

function DisplayReleaseTask(~)
% This function is available as "DisplayRelease" for the build plan.
disp(datetime("now", TimeZone="UTC", Format="uuuu-MM-dd HH:mm:ss"))
disp(matlabRelease)
% Stop here when the MATLAB release is not the one expected by this branch.
mus2.TestUtil.checkMatlabRelease
end  % local function

function WarmUpTask(~)
% This function is available as "WarmUp" for the build plan.
%
% This warm-up is defined only in this root build file, which runs all the tests.
% The build files in the component folders (e.g., Test/AppUtil/buildfile.m) do not have it
% on purpose. When the tests of a single component are started with such a build file or with
% runtests, the first test that uses graphics or Simulink can see the one-time warning.
% Run mus2.TestUtil.warmUp before the tests in that case if the warning matters.
%
% Use the graphics and Simulink features once before the tests start so that one-time warnings of
% the machine (e.g., no graphics acceleration) do not appear in the middle of a test.
mus2.TestUtil.warmUp
end  % local function

function CleanupRefsubTask(~)
% This function is available as "CleanupRefsub" for the build plan.
%
% Delete default_refsub.mdl (or default_refsub.slx) files from the folder tree before
% starting a test process. These files must be deleted to prevent shadowing.
target = "default_refsub";
files = mus2.FileUtil.getFileFullPath(target, ReturnMultipleMatches=true, ReturnIfNotFound=true);
if isscalar(files) && (files == "")

  return

end
disp("Cleaning " + numel(files) + target + " file(s).")
for k = 1:numel(files)
  delete(files{k});
end  % for
end  % local function
