classdef unittest_getDoubleValueFromBlockParameter < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser, testBrowser command
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup_1(testcase)
      %%
      % Close all before test
      close all
      bdclose all
      evalin("base", "clearvars")

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAllAfterTest)
      function closeAllAfterTest
        % Close/delete all figure windows. This closes/deletes not only the test targets but also
        % all the other figure windows too to provide clean state for the next test.
        figs = findall(0, Type="Figure");
        if not(any(isempty(figs)))
          disp("Deleting figures (" + numel(figs) + ")")
          delete(figs)
        end  % if

        bdclose all

        % Do not clear variables in the base workspace at the end of a test
        % to make it easy to debug after test if necessary.

      end  % nested function
    end  % function

  end  % methods

  methods (Test)
    % Functions in this "Test" section are the tests.
    % Before each function in this section runs, functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    function ErrorTest_1(testcase)
      verifyError(testcase, @test_target, "getDoubleValueFromBlockParameter:EmptyBlockPath")
      function test_target()
        mus2.ModelUtil.getDoubleValueFromBlockParameter
      end  % nested function
    end  % function

    function ErrorTest_2(testcase)
      verifyError(testcase, @test_target, "getDoubleValueFromBlockParameter:EmptyBlockParameterName")
      function test_target()
        mus2.ModelUtil.getDoubleValueFromBlockParameter("dummy_model_name")
      end  % nested function
    end  % function

    function PassingTest_1(~)
      DemoScript_getDoubleValueFromBlockParameter
    end  % function

    function Test_1(testcase)
      model_name = "ModelForTesting_getDoubleValueFromBlockParameter_24b";
      load_system(model_name)
      block_path = model_name + "/Constant1";
      actual = mus2.ModelUtil.getDoubleValueFromBlockParameter(block_path, "Value");
      expected = 1.23;
      verifyEqual(testcase, actual, expected)
    end  % function

    function Test_2(testcase)
      model_name = "ModelForTesting_getDoubleValueFromBlockParameter_24b";
      load_system(model_name)
      block_path = model_name + "/1-D Lookup Table1";

      actual = mus2.ModelUtil.getDoubleValueFromBlockParameter(block_path, "BreakpointsForDimension1");
      expected = -5 : 5;
      verifyEqual(testcase, actual, expected)

      actual = mus2.ModelUtil.getDoubleValueFromBlockParameter(block_path, "Table");
      expected = tanh(-5 : 5);
      verifyEqual(testcase, actual, expected)
    end  % function

    function Test_3(testcase)
      model_name = "ModelForTesting_getDoubleValueFromBlockParameter_24b";
      load_system(model_name)
      block_path = model_name + "/Motor & Drive (System Level)1";
      actual = mus2.ModelUtil.getDoubleValueFromBlockParameter(block_path, "eff");
      expected = 100;
      verifyEqual(testcase, actual, expected)
    end  % function

  end  % methods
end  % classdef
