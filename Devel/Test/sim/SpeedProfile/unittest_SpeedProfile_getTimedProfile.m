classdef unittest_SpeedProfile_getTimedProfile < matlab.unittest.TestCase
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

    function char_twoZones_zone2StartTime(testcase)
      %%
      % Characterization test: pins the current behavior (cl-1-analysis.md, finding 1).
      % InitialTime(1) is absolute, but InitialTime(2) is added to the end time of zone 1
      % in spliceZones. Zone 1 ends at t = 3.8195, so zone 2 starts at 3.8195 + 5 = 8.8195.
      % Step 2 will intentionally change this expected value.

      timed_profile = mus1.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = 0:8, ...
        SpeedProfile = [0 2 2 2 0 3 4 3 0], ...
        InitialTime = [0 5], ...
        InitialMoveDuration = 1, ...
        NumInterpPoints = 25 );

      t_at_junction = timed_profile.TDerived(abs(timed_profile.XRefined - 4) < 1e-12);

      verifyEqual(testcase, t_at_junction, [3.819475345; 8.819475345], RelTol=1e-4)

    end  % function

    function errorcase_negativeInitialTime(testcase)
      %%
      % A negative InitialTime is rejected by the arguments block of the public API,
      % not deep inside the call chain.

      verifyError(testcase, @test_target, "MATLAB:validators:mustBeNonnegative")
      function test_target()
        mus1.sim.SpeedProfile.getTimedProfile( ...
          HorizontalPosition = {[0 1 2]}, ...
          SpeedProfile       = {[0 1 0]}, ...
          InitialTime        = -1 );
      end  % nested function

    end  % function

  end  % methods
end  % classdef
