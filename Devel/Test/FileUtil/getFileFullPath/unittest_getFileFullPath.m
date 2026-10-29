classdef unittest_getFileFullPath < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2025 The MathWorks, Inc.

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
        mus2.FileUtil.getFileFullPath
      end  % nested function
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @() test_target, "getFileFullPath:InvalidFileName")
      function test_target
        mus2.FileUtil.getFileFullPath("")
      end  % nested function
    end  % function

    function Test_error_3(testcase)
      verifyError(testcase, @() test_target, "getFileFullPath:FileNotFound")
      function test_target
        mus2.FileUtil.getFileFullPath("test-test-test")
      end  % nested function
    end  % function

    % -------------------------------------------------------------------------
    % Match exactly one file.

    function SingleMatch_PassingTest_1(~)
      % There is only 1 match.
      mus2.FileUtil.getFileFullPath("unittest_getFileFullPath");
    end  % function

    % -------------------------------------------------------------------------
    % Multiple match

    function MultipleMatch_error_1(testcase)
      % There are 2 matches, for which generate an error.
      verifyError(testcase, @() test_target, "getFileFullPath:TwoOrMoreMatches")
      function test_target
        mus2.FileUtil.getFileFullPath("sample file getFileFullPath.txt")  % !test-target
      end  % nested function
    end  % function

    function MultipleMatch_warning_1(testcase)
      % There are 2 matches, for which issue a warning.
      verifyWarning(testcase, @test_target, "getFileFullPath:TwoOrMoreMatches")
      function test_target
        mus2.FileUtil.getFileFullPath("sample file getFileFullPath.txt", WarningOnMultipleMatch=true)  % !test-target
      end  % nested function
    end  % function

    function MultipleMatch_1(testcase)
      % There are 2 matches. Get them normally.
      result = mus2.FileUtil.getFileFullPath("sample file getFileFullPath.txt", ReturnMultipleMatches=true);
      verifyTrue(testcase, numel(result) > 1)  % !test-target
    end  % function

  end  % methods
end  % classdef
