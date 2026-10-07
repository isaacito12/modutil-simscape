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

    function char_singleZone_endTime(testcase)
      %%
      % Characterization test: pins the current behavior (cl-1-analysis.md, findings 2 and 3).
      % This is the single-zone reference for zone 2 of char_twoZones_zone2StartTime
      % in unittest_SpeedProfile_getTimedProfile, but with N = 13 instead of 25 points.
      % Steps 3 and 4 will intentionally change this expected value.

      data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], ...
        SpeedProfile = [0 3 4 3 0], ...
        InitialTime = 5, ...
        InitialMoveDuration = 1, ...
        NumInterp = 13 );

      verifyEqual(testcase, data.Table1.TDerived(end), 7.514620509, RelTol=1e-4)

    end  % function

    function char_resolutionDependence(testcase)
      %%
      % Characterization test: pins the current behavior (cl-1-analysis.md, finding 3).
      % With makima on v, v is proportional to (x - x0) near a rest point, so the integral
      % of dx/v diverges logarithmically. The zone duration therefore keeps growing with N
      % instead of converging. Step 4b will intentionally replace this test.

      num_interp = [5 13 41 401];
      expected_duration = [0.9166666667 1.514620509 2.169454855 3.424397520];

      duration = zeros(size(num_interp));
      for k = 1 : numel(num_interp)
        data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [4 5 6 7 8], ...
          SpeedProfile = [0 3 4 3 0], ...
          InitialTime = 0, ...
          InitialMoveDuration = 0, ...
          NumInterp = num_interp(k) );
        duration(k) = data.Table1.TDerived(end);
      end  % for

      verifyEqual(testcase, duration, expected_duration, RelTol=1e-4)

    end  % function

    function test_firstSpeedEqualToThreshold_treatedAsZero(testcase)
      %%
      % A first speed equal to SpeedThreshold is treated as zero, i.e., the zone starts from rest.
      % The first segment takes InitialMoveDuration = 1. The others take dx/v = 1/2 = 0.5.

      data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1 2], ...
        SpeedProfile = [1e-6 2 2], ...
        SpeedThreshold = 1e-6, ...
        InitialTime = 0, ...
        InitialMoveDuration = 1, ...
        NumInterp = 3 );

      verifyEqual(testcase, data.Table1.VRefined, [0 2 2]', AbsTol=1e-12)
      verifyEqual(testcase, data.Table1.TDerived, [0 1 1.5]', AbsTol=1e-12)

    end  % function

  end  % methods
end  % classdef
