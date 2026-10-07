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
      % Updated in Step 4a (rule T, dt = 2*dx/(v_k + v_{k+1})): 7.514620509 -> 7.744270320.
      % Step 4b will intentionally change this expected value again.

      data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], ...
        SpeedProfile = [0 3 4 3 0], ...
        InitialTime = 5, ...
        InitialMoveDuration = 1, ...
        NumInterp = 13 );

      verifyEqual(testcase, data.Table1.TDerived(end), 7.744270320, RelTol=1e-4)

    end  % function

    function char_resolutionDependence(testcase)
      %%
      % Characterization test: pins the current behavior (cl-1-analysis.md, finding 3).
      % With makima on v, v is proportional to (x - x0) near a rest point, so the integral
      % of dx/v diverges logarithmically. The zone duration therefore keeps growing with N
      % instead of converging. Step 4b will intentionally replace this test.
      % Updated in Step 4a (rule T). Before, with rule L: [0.9166666667 1.514620509 2.169454855 3.424397520].
      % N = 5 by hand: the grid is the specified points, so dt = [0, 2/7, 2/7, 2/3] and the
      % duration is 4/7 + 2/3 = 1.2380952381.

      num_interp = [5 13 41 401];
      expected_duration = [1.2380952381 1.744270320 2.381693543 3.634976632];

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
      % The first segment takes InitialMoveDuration = 1. The other takes 2*dx/(v_k + v_{k+1}) = 2/4 = 0.5.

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

    function test_constantSpeed_timeEqualsDistanceOverSpeed(testcase)
      %%
      % Step 4a. Constant speed 2 over a distance of 10 takes 10/2 = 5, at any resolution.

      for num_interp = [2 5 101]
        data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [0 10], SpeedProfile = [2 2], NumInterp = num_interp );

        verifyEqual(testcase, data.Table1.TDerived(end), 5, AbsTol=1e-12)
      end  % for

    end  % function

    function test_linearSpeedInX_convergesToLog(testcase)
      %%
      % Step 4a. Makima through two points is linear, so v(x) = 1 + x on [0 1] and the exact time
      % is the integral of 1/(1 + x), i.e., ln 2. Rule T has a second-order error, about 4.9e-6
      % at N = 81. Rule L has a first-order error, about 3.1e-3.

      data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1], SpeedProfile = [1 2], NumInterp = 81 );

      verifyLessThan(testcase, abs(data.Table1.TDerived(end) - log(2)), 1e-5)

    end  % function

    function test_quadratureOrder(testcase)
      %%
      % Step 4a. Halving the grid spacing (N -> 2N - 1) divides the error by 4 for a second-order
      % rule, so log2(err(N)/err(2N - 1)) is 2. The end speeds differ on purpose: if they are
      % equal, the first-order error term of rule L cancels and L also looks second order.

      num_interp = [21 41 81];
      err = zeros(size(num_interp));
      for k = 1 : numel(num_interp)
        data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [0 1], SpeedProfile = [1 2], NumInterp = num_interp(k) );
        err(k) = data.Table1.TDerived(end) - log(2);
      end  % for

      verifyEqual(testcase, log2(err(1:end-1) ./ err(2:end)), [2 2], AbsTol=0.1)

    end  % function

    function test_reversalSymmetry(testcase)
      %%
      % Step 4a. Driving the profile backwards takes the same time. Makima and the grid are
      % symmetric, and rule T is symmetric in v_k and v_{k+1}. Rule L differs by about 0.05 here.
      x = 0:4;
      vx = [1 5 3 4 2];

      data_forward = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = x, SpeedProfile = vx, NumInterp = 41 );
      data_backward = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = x, SpeedProfile = fliplr(vx), NumInterp = 41 );

      verifyEqual(testcase, data_forward.Table1.TDerived(end), data_backward.Table1.TDerived(end), AbsTol=1e-12)

    end  % function

    function test_backCalculatedPosition(testcase)
      %%
      % Step 4a. With rule T, the mean speed (v_k + v_{k+1})/2 times dt_k is the segment length,
      % so the positions follow back from v and t. The first segment starts from rest and takes
      % InitialMoveDuration (Step 4b), so it is excluded.

      data = mus1.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], SpeedProfile = [0 3 4 3 0], ...
        InitialMoveDuration = 1, NumInterp = 25 );

      x_refined = data.Table1.XRefined;
      v_refined = data.Table1.VRefined;
      dt = diff(data.Table1.TDerived);
      dx_derived = (v_refined(2:end-1) + v_refined(3:end)) / 2 .* dt(2:end);

      verifyEqual(testcase, x_refined(2) + cumsum(dx_derived), x_refined(3:end), AbsTol=1e-10)

    end  % function

  end  % methods
end  % classdef
