classdef unittest_SpeedProfile_buildSingleZoneData < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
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

    function PassingTest_1_1(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_1_live")
      end  % nested function
    end  % function

    function PassingTest_1_2(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_2_live")
      end  % nested function
    end  % function

    function PassingTest_1_3(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_3_live")
      end  % nested function
    end  % function

    function PassingTest_1_4(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_4_live")
      end  % nested function
    end  % function

    function PassingTest_1_5(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_5_live")
      end  % nested function
    end  % function

    function PassingTest_1_6(testcase)
      verifyWarningFree(testcase, @test_target)
      function test_target
        evalin("base", "Validation_SpeedProfile_1_buildSingleZoneData_1_6_live")
      end  % nested function
    end  % function

  end  % methods
end  % classdef
