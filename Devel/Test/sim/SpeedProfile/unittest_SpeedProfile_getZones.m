classdef unittest_SpeedProfile_getZones < matlab.unittest.TestCase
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

    function one_zone_1_1(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1], SpeedProfile=[0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1]})
      verifyEqual(testcase, result.ZonedV, {[0 0]})
    end  % function

    function one_zone_1_2(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[1 2], SpeedProfile=[0 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[1 2]})
      verifyEqual(testcase, result.ZonedV, {[0 1]})
    end  % function

    function one_zone_1_3(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[1 2], SpeedProfile=[1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[1 2]})
      verifyEqual(testcase, result.ZonedV, {[1 0]})
    end  % function

    function one_zone_1_4(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1], SpeedProfile=[1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1]})
      verifyEqual(testcase, result.ZonedV, {[1 1]})
    end  % function

    % -------------------------------------------------------------------------

    function one_zone_2_1(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[1 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2]})
      verifyEqual(testcase, result.ZonedV, {[1 1 1]})
    end  % function

    function one_zone_2_2(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[0 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2]})
      verifyEqual(testcase, result.ZonedV, {[0 1 1]})
    end  % function

    function one_zone_2_3(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[1 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2]})
      verifyEqual(testcase, result.ZonedV, {[1 1 0]})
    end  % function

    function one_zone_2_4(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[0 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0]})
    end  % function

    % -------------------------------------------------------------------------

    function one_zone_3_1(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2 3], SpeedProfile=[1 1 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[1 1 1 1]})
    end  % function

    function one_zone_3_2(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2 3], SpeedProfile=[0 1 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[0 1 1 1]})
    end  % function

    function one_zone_3_3(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2 3], SpeedProfile=[1 1 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[1 1 1 0]})
    end  % function

    function one_zone_3_4(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2 3], SpeedProfile=[0 1 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 1)
      verifyEqual(testcase, result.ZonedX, {[0 1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[0 1 1 0]})
    end  % function

    %% ========================================================================

    function two_zones_1_1(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[0 0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2]})
      verifyEqual(testcase, result.ZonedV, {[0 0], [0 0]})
    end  % function

    function two_zones_1_2(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[0 0 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2]})
      verifyEqual(testcase, result.ZonedV, {[0 0], [0 1]})
    end  % function

    function two_zones_1_3(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[1 0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 0]})
    end  % function

    function two_zones_1_4(testcase)
      result = mus2.sim.SpeedProfile.getZones(HorizontalPosition=[0 1 2], SpeedProfile=[1 0 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 1]})
    end  % function

    % -------------------------------------------------------------------------

    function two_zones_2_1(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3], ...
        SpeedProfile       = [1 0 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 1 1]})
    end  % function

    function two_zones_2_2(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3], ...
        SpeedProfile       = [1 0 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2 3]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 1 0]})
    end  % function

    function two_zones_2_3(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3], ...
        SpeedProfile       = [0 1 0 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0], [0 1]})
    end  % function

    % -------------------------------------------------------------------------

    function two_zones_3_1(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4], ...
        SpeedProfile       = [0 1 0 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3 4]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0], [0 1 1]})
    end  % function

    function two_zones_3_2(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5], ...
        SpeedProfile       = [0 1 0 1 1 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3 4 5]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0], [0 1 1 1]})
    end  % function

    function two_zones_3_3(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5 6], ...
        SpeedProfile       = [0 1 1 0 1 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1 2 3], [3 4 5 6]})
      verifyEqual(testcase, result.ZonedV, {[0 1 1 0], [0 1 1 0]})
    end  % function

    %% ========================================================================

    function three_zones_1_1(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3], ...
        SpeedProfile       = [0 0 0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 3)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2], [2 3]})
      verifyEqual(testcase, result.ZonedV, {[0 0], [0 0], [0 0]})
    end  % function

    function three_zones_2_1(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5], ...
        SpeedProfile       = [1 0 1 0 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 3)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2 3], [3 4 5]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 1 0], [0 1 0]})
    end  % function

    function three_zones_2_2(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5], ...
        SpeedProfile       = [0 1 0 1 0 1], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 3)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3 4], [4 5]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0], [0 1 0], [0 1]})
    end  % function

    function three_zones_2_3(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5], ...
        SpeedProfile       = [0 1 0 1 0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 3)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3 4], [4 5]})
      verifyEqual(testcase, result.ZonedV, {[0 1 0], [0 1 0], [0 0]})
    end  % function

    %% ========================================================================

    function four_zones_1_1(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4], ...
        SpeedProfile       = [0 0 0 0 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 4)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2], [2 3], [3 4]})
      verifyEqual(testcase, result.ZonedV, {[0 0], [0 0], [0 0], [0 0]})
    end  % function

    function four_zones_2_3(testcase)
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4 5], ...
        SpeedProfile       = [1 0 0 0 1 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 4)
      verifyEqual(testcase, result.ZonedX, {[0 1], [1 2], [2 3], [3 4 5]})
      verifyEqual(testcase, result.ZonedV, {[1 0], [0 0], [0 0], [0 1 0]})
    end  % function

    %% ========================================================================

    function test_negativeRoundOff_isZoneBoundary(testcase)
      %%
      % A sample below ZeroSpeedThreshold in magnitude is set to exactly 0, also if it is
      % negative round-off. Before, the boundary kept -1e-17 and buildZoneData rejected it.
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4], ...
        SpeedProfile       = [0 2 -1e-17 2 0], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedX, {[0 1 2], [2 3 4]})
      verifyEqual(testcase, result.ZonedV, {[0 2 0], [0 2 0]})
    end  % function

    function test_nearZero_setToZero(testcase)
      %%
      % Near-zero samples at the ends of the profile and positive round-off are set to exactly 0 too.
      result = mus2.sim.SpeedProfile.getZones( ...
        HorizontalPosition = [0 1 2 3 4], ...
        SpeedProfile       = [-1e-17 2 1e-12 2 1e-9], ZeroSpeedThreshold=1e-6);
      verifyEqual(testcase, result.NumZones, 2)
      verifyEqual(testcase, result.ZonedV, {[0 2 0], [0 2 0]})
    end  % function

  end  % methods
end  % classdef
