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

      % This creates "markdown" folder and move generated files in there.
      % The newly created folder is not deleted after this test
      % so that it can be inspected later.
      mus2.FileUtil.exportToMarkdown(target_fullpath);  % !test-target

    end  % function

    function PassingTest_2(testcase)
      if isMATLABReleaseOlderThan("R2025a")
        % R2024b or older
        mus2.FileUtil.displayTimeAndFileLocation("Plain-text Live Script is supported in R2025a or newer.");
        disp("!Skipping")

        return

      end  % if

      target_file = "sampleScript_exportToMarkdown_2";
      target_fullpath = which(target_file);
      verifyTrue(testcase, not(isempty(target_fullpath)))

      % This creates "markdown" folder and move generated files in there.
      % The newly created folder is not deleted after this test
      % so that it can be inspected later.
      mus2.FileUtil.exportToMarkdown(target_fullpath);

    end  % function

    function PassingTest_3(testcase)
      if isMATLABReleaseOlderThan("R2025a")
        % R2024b or older
        mus2.FileUtil.displayTimeAndFileLocation("Plain-text Live Script is supported in R2025a or newer.");
        disp("!Skipping")

        return

      end  % if

      target_file = "sampleScript_exportToMarkdown_2";
      target_fullpath = which(target_file);
      verifyTrue(testcase, not(isempty(target_fullpath)))

      % This creates "test-markdown" folder and move generated files in there.
      % The newly created folder is not deleted after this test
      % so that it can be inspected later.
      mus2.FileUtil.exportToMarkdown(target_fullpath, MarkdownFolderPath="test-markdown", ...
        MediaFolderName="test-media", DisplayInfo=false);

    end  % function

  end  % methods
end  % classdef
