classdef unittest_SpeedProfile_buildZoneData < matlab.unittest.TestCase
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

    function test_noNegativeSpeed_1(testcase)
      %%
      % Step 4b. With makima on v, the refinement of this profile undershot below zero between
      % x = 770 and 800, and buildSingleZoneData threw NegativeSpeedNotAllowed (former errorcase_1).
      % Since Step 4b, the last segment, 770 to 800, stops at rest with an end cap instead of
      % makima, and the cap's speed is positive by construction.

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
        SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  5  0  ], ...
        ZeroSpeedThreshold = 1e-6, ...
        MaxStep = 2 );

      verifyNumElements(testcase, zoned_data, 1)
      verifyGreaterThanOrEqual(testcase, zoned_data.Table1.VRefined, 0)
      % The cap points are equally spaced in time, so the points next to rest have small but
      % positive speeds. On the moving segments, the speed stays well above zero.
      verifyGreaterThan(testcase, zoned_data.Table1.VRefined(2:end-1), 0)
      x_refined = zoned_data.Table1.XRefined;
      is_moving = (x_refined >= 50) & (x_refined <= 770);
      verifyGreaterThanOrEqual(testcase, min(zoned_data.Table1.VRefined(is_moving)), 0.1)

    end  % function

    function test_strictascend_1(testcase)
      %%
      % The profile starts from rest. The first segment accelerates from rest and takes a
      % positive time (Step 4b), so no two refined points have the same time.

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
        SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  10  0  ], ...
        ZeroSpeedThreshold = 1e-6, ...
        MaxStep = 2 );

      verifyNumElements(testcase, zoned_data, 1)
      verifyTrue(testcase, issorted(zoned_data.Table1.TDerived, "strictascend"))

    end  % function

    function test_1zone_1(testcase)
      %%
      % Constant speed 1 without rest: each unit segment takes dx/v = 1/1 = 1.
      x  = [0 1 2];
      vx = [1 1 1];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1);

      verifyNumElements(testcase, zoned_data, 1)

      verifyEqual(testcase, zoned_data.Table1.XRefined, [0 1 2]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.VRefined, [1 1 1]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.TDerived, [0 1 2]', AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table2.DXRefined, [1 1]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table2.DTRefined, [1 1]', AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table3.X, x')
      verifyEqual(testcase, zoned_data.Table3.V, vx')
      verifyEqual(testcase, zoned_data.Table3.TIdentified, [0 1 2]', AbsTol=1e-12)

    end  % function

    function test_1zone_2(testcase)
      %%
      % Start and stop at rest. The middle segments run at constant speed 1 (makima is flat
      % there) and take 1 each. The end caps meet a flat makima, so each takes 2*dx/v = 2
      % (sigma = 0 in solveEndCap). So t = [0 2 3 4 6] at the specified points.
      % The cap speed is v = 3s^2 - 2s^3 with s = t/2, and the distance is 2(s^3 - s^4/2).
      % The largest cap speed 1 times the duration 2 is 2 grid steps, so each cap has 3 points
      % equally spaced in time: s = 0, 1/2, 1, at the distances 0, 0.1875, 1 and the speeds 0, 0.5, 1.
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1 );

      verifyNumElements(testcase, zoned_data, 1)

      verifyEqual(testcase, zoned_data.Table1.XRefined, [1 1.1875 2 3 4 4.8125 5]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.VRefined, [0 0.5 1 1 1 0.5 0]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.TDerived, (0:6)', AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table2.DXRefined, [0.1875 0.8125 1 1 0.8125 0.1875]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table2.DTRefined, ones(6, 1), AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table3.X, x')
      verifyEqual(testcase, zoned_data.Table3.V, vx')
      verifyEqual(testcase, zoned_data.Table3.TIdentified, [0 2 3 4 6]', AbsTol=1e-12)

    end  % function

    function test_1zone_3(testcase)
      %%
      % Same as test_1zone_2, but ZoneStartTime = 3 shifts all times by 3.
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1, ...
        ZoneTiming = "ZoneStartTime", ...
        ZoneStartTime = 3 );

      verifyEqual(testcase, zoned_data.Table1.TDerived, (0:6)' + 3, AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table2.DTRefined, ones(6, 1), AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table3.TIdentified, [0 2 3 4 6]' + 3, AbsTol=1e-12)

    end  % function

    function errorcase_SpeedProfileMustBeDouble(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:SpeedProfileMustBeDouble")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = [0 1 2], ...
          SpeedProfile       = {[1 1 1]} );
      end  % nested function

    end  % function

    function errorcase_FirstAndLastSpeed_first(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:FirstAndLastSpeedProfileMustBeNonnegative")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2]}, ...
          SpeedProfile       = {[-1 1 0]} );
      end  % nested function

    end  % function

    function errorcase_FirstAndLastSpeed_last(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:FirstAndLastSpeedProfileMustBeNonnegative")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2]}, ...
          SpeedProfile       = {[0 1 -1]} );
      end  % nested function

    end  % function

    function errorcase_SpeedProfileMustBePositive(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:SpeedProfileMustBePositive")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2 3]}, ...
          SpeedProfile       = {[0 0 1 0]} );
      end  % nested function

    end  % function

    function test_refinedGridSpacing(testcase)
      %%
      % L = 10, MaxStep = 3: ceil(10/3) + 1 = 5 points, dx = 10/4 = 2.5 (<= 3).
      % The grid includes both end points.

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 5 10], SpeedProfile = [1 1 1], MaxStep = 3 );

      verifyEqual(testcase, zoned_data.Table1.XRefined, (0 : 2.5 : 10)', AbsTol=1e-12)

    end  % function

    function test_refinedGridSpacing_exactMultiple(testcase)
      %%
      % L = 4, MaxStep = 1/6: L/MaxStep is 24 up to round-off, so 25 points (not 26).

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = 0:4, SpeedProfile = [1 1 1 1 1], MaxStep = 1/6 );

      verifyEqual(testcase, zoned_data.Table1.XRefined, (0:24)' / 6, AbsTol=1e-12)

    end  % function

    function test_unevenZones_sameSpacing(testcase)
      %%
      % Zones of length 1 and 100 with MaxStep = 0.5 both have the grid step 0.5: the points are
      % at most 0.5 apart, and the moving segments of zone 2 (26 to 76) are on the grid. The caps
      % have more points, equally spaced in time.

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 0.5 1 26 51 76 101], ...
        SpeedProfile       = [0 1   0 10 15 10 0  ], ...
        MaxStep = 0.5 );

      verifyNumElements(testcase, zoned_data, 2)
      for zone_k = 1:2
        verifyLessThanOrEqual(testcase, zoned_data(zone_k).Table2.DXRefined, 0.5 + 1e-12)
      end  % for
      x_refined = zoned_data(2).Table1.XRefined;
      verifyEqual(testcase, x_refined(x_refined >= 26 & x_refined <= 76), (26 : 0.5 : 76)', AbsTol=1e-12)

    end  % function

    function errorcase_nonpositiveMaxStep(testcase)
      %%

      verifyError(testcase, @test_target, "MATLAB:validators:mustBePositive")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          MaxStep            = 0 );
      end  % nested function

    end  % function

    function errorcase_InvalidZoneStartTime(testcase)
      %%
      % ZoneStartTime needs one value per zone.

      verifyError(testcase, @test_target, "buildZoneData:InvalidZoneStartTime")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime", ...
          ZoneStartTime      = [0 5 9] );
      end  % nested function

    end  % function

    function errorcase_negativeZoneStartTime(testcase)
      %%
      % Negative ZoneStartTime in any zone is rejected by the arguments block.

      verifyError(testcase, @test_target, "MATLAB:validators:mustBeNonnegative")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime", ...
          ZoneStartTime      = [0 -1] );
      end  % nested function

    end  % function

    function errorcase_InvalidStopDuration(testcase)
      %%
      % StopDuration needs a scalar or one value per gap. Two zones have one gap.

      verifyError(testcase, @test_target, "buildZoneData:InvalidStopDuration")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          StopDuration       = [1 2] );
      end  % nested function

    end  % function

    function errorcase_overlappingZones(testcase)
      %%
      % Zone 1 ends after t = 0, so zone 2 cannot start at t = 0.

      verifyError(testcase, @test_target, "buildZoneData:OverlappingZones")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime", ...
          ZoneStartTime      = [0 0] );
      end  % nested function

    end  % function

    function test_otherTimingOptionIgnored_ZoneStartTime(testcase)
      %%
      % ZoneStartTime is not used in "StopDuration" mode, so it is ignored, even with a length
      % that does not match the number of zones.

      expected = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = {[0 1 2], [2 3 4]}, ...
        SpeedProfile       = {[0 1 0], [0 1 0]}, ...
        ZoneTiming         = "StopDuration", ...
        StopDuration       = 1 );

      for zone_start_time = {[0 5], [0 5 9]}
        actual = mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "StopDuration", ...
          StopDuration       = 1, ...
          ZoneStartTime      = zone_start_time{1} );

        verifyEqual(testcase, actual, expected)
      end  % for

    end  % function

    function test_otherTimingOptionIgnored_StopDuration(testcase)
      %%
      % StopDuration is not used in "ZoneStartTime" mode, so it is ignored, even with a length
      % that does not match the number of gaps.

      expected = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = {[0 1 2], [2 3 4]}, ...
        SpeedProfile       = {[0 1 0], [0 1 0]}, ...
        ZoneTiming         = "ZoneStartTime", ...
        ZoneStartTime      = [0 5] );

      for stop_duration = {1, [1 2 3]}
        actual = mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime", ...
          ZoneStartTime      = [0 5], ...
          StopDuration       = stop_duration{1} );

        verifyEqual(testcase, actual, expected)
      end  % for

    end  % function

    function errorcase_otherTimingOptionStillValidated(testcase)
      %%
      % The ignored option is still checked by the arguments block (here: negative).

      verifyError(testcase, @test_target, "MATLAB:validators:mustBeNonnegative")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "StopDuration", ...
          ZoneStartTime      = [0 -5] );
      end  % nested function

    end  % function

    function errorcase_missingZoneStartTime(testcase)
      %%
      % "ZoneStartTime" mode needs ZoneStartTime.

      verifyError(testcase, @test_target, "buildZoneData:MissingZoneStartTime")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime" );
      end  % nested function

    end  % function

  end  % methods
end  % classdef
