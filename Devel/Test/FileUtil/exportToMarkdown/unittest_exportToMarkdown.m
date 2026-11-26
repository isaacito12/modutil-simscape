classdef unittest_exportToMarkdown < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2025-2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this section always run before each test defined in the Test section runs.

    function test_method_setup_1(testcase)
      function closeAll
        close all
        bdclose all
      end  % nested function
      closeAll
      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAll)
    end  % function

  end  % methods

  methods (Test)
    % Functions in this "Test" section are the tests.
    % Before each function in this section runs, functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    function Test_error_1(testcase)
      verifyError(testcase, @() test_target, "MATLAB:minrhs")
      function test_target
        mus2.FileUtil.exportToMarkdown
      end  % nested function
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @() test_target, "isLiveScript:NotFile")
      function test_target
        mus2.FileUtil.exportToMarkdown("")
      end  % nested function
    end  % function

    function PassingTest_1(testcase)
      target_file = "sampleScript_exportToMarkdown_1";
      target_fullpath = which(target_file);
      verifyTrue(testcase, not(isempty(target_fullpath)))

      % The generated files are in a temporary folder, not in the folder under version control.
      % The folder is not deleted after this test so that the files can be inspected later.
      markdown_folder = prepareOutputFolder(testcase, "markdown-1");
      mus2.FileUtil.exportToMarkdown(target_fullpath, MarkdownFolderPath=markdown_folder, DisplayInfo=false);  % !test-target

      verifyTrue(testcase, isfile(fullfile(markdown_folder, target_file + ".md")))
      verifyTrue(testcase, isfile(fullfile(markdown_folder, "media", target_file + "_media", "figure_0.png")))
    end  % function

    function PassingTest_2(testcase)

      target_file = "sampleScript_exportToMarkdown_2";
      target_fullpath = which(target_file);
      verifyTrue(testcase, not(isempty(target_fullpath)))

      % The generated files are in a temporary folder, not in the folder under version control.
      % The folder is not deleted after this test so that the files can be inspected later.
      markdown_folder = prepareOutputFolder(testcase, "markdown-2");
      mus2.FileUtil.exportToMarkdown(target_fullpath, MarkdownFolderPath=markdown_folder, DisplayInfo=false);

      verifyTrue(testcase, isfile(fullfile(markdown_folder, target_file + ".md")))
      verifyTrue(testcase, isfile(fullfile(markdown_folder, "media", target_file + "_media", "figure_0.png")))
    end  % function

    function PassingTest_3(testcase)

      target_file = "sampleScript_exportToMarkdown_2";
      target_fullpath = which(target_file);
      verifyTrue(testcase, not(isempty(target_fullpath)))

      % The generated files are in a temporary folder, not in the folder under version control.
      % The folder is not deleted after this test so that the files can be inspected later.
      markdown_folder = prepareOutputFolder(testcase, "test-markdown");
      mus2.FileUtil.exportToMarkdown(target_fullpath, MarkdownFolderPath=markdown_folder, ...
        MediaFolderName="test-media", DisplayInfo=false);

      verifyTrue(testcase, isfile(fullfile(markdown_folder, target_file + ".md")))
      verifyTrue(testcase, isfile(fullfile(markdown_folder, "test-media", target_file + "_media", "figure_0.png")))
    end  % function

  end  % methods
end  % classdef

function folder = prepareOutputFolder(testcase, name)
% Return the path of an empty folder for the generated files in the temporary output folder
% of this test class. The folder is created by the export function.
folder = fullfile(mus2.TestUtil.getTestOutputFolder("unittest_exportToMarkdown"), name);
if isfolder(folder)
  rmdir(folder, "s")
end  % if
verifyFalse(testcase, isfolder(folder))
end  % local function
