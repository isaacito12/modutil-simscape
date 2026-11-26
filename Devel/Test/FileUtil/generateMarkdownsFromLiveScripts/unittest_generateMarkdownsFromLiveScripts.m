classdef unittest_generateMarkdownsFromLiveScripts < matlab.unittest.TestCase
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
        mus2.FileUtil.generateMarkdownsFromLiveScripts
      end  % nested function
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @() test_target, "isLiveScript:NotFile")
      function test_target
        mus2.FileUtil.generateMarkdownsFromLiveScripts("")
      end  % nested function
    end  % function

    function PassingTest_1(testcase)
      % Create 2 new markdown files from live scripts.

      % The generated files are in a temporary folder, not in the folder under version control.
      markdown_folder = fullfile(mus2.TestUtil.getTestOutputFolder(mfilename), "markdown");
      if isfolder(markdown_folder)
        rmdir(markdown_folder, "s")
      end  % if

      target_file_1 = "sampleScript_generateMarkdownsFromLiveScripts_1";
      target_fullpath_1 = string(which(target_file_1));
      verifyTrue(testcase, not(isempty(target_fullpath_1)))

      target_file_2 = "sampleScript_generateMarkdownsFromLiveScripts_2";
      target_fullpath_2 = string(which(target_file_2));
      verifyTrue(testcase, not(isempty(target_fullpath_2)))

      % The folder is not deleted after this test so that the files can be inspected later.
      tf = mus2.FileUtil.generateMarkdownsFromLiveScripts( ...
        [target_fullpath_1, target_fullpath_2], MarkdownFolderPath=markdown_folder, DisplayInfo=false);

      verifyTrue(testcase, numel(tf) == 2)
      verifyTrue(testcase, all(tf))
      verifyTrue(testcase, isfile(fullfile(markdown_folder, target_file_1 + ".md")))
      verifyTrue(testcase, isfile(fullfile(markdown_folder, target_file_2 + ".md")))
    end  % function

  end  % methods
end  % classdef
