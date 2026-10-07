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

    function errorcase_1(testcase)
      %%
      % The makima refinement of this profile undershoots below zero between x = 770 and 800.
      % The negative speed is detected in buildSingleZoneData, so the error ID comes from there.

      verifyError(testcase, @test_target, "buildSingleZoneData:NegativeSpeedNotAllowed")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
          SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  5  0  ], ...
          ZeroSpeedThreshold = 1e-6, ...
          NumInterpPoints = 400 );
      end  % nested function

    end  % function

    function test_strictascend_1(testcase)
      %%
      % InitialMoveDuration must be positive here. With 0, the first two refined points have the
      % same time because the profile starts from rest.

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
        SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  10  0  ], ...
        ZeroSpeedThreshold = 1e-6, ...
        NumInterpPoints = 400, ...
        InitialMoveDuration = 1 );

      verifyNumElements(testcase, zoned_data, 1)
      verifyTrue(testcase, issorted(zoned_data.Table1.TDerived, "strictascend"))

    end  % function

    function test_1zone_1(testcase)
      %%
      % Constant speed 1 without rest: each unit segment takes dx/v = 1/1 = 1.
      x  = [0 1 2];
      vx = [1 1 1];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x));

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
      % Start and stop at rest. The first segment takes InitialMoveDuration = 2.
      % The other segments use the left-point rule dx/v = 1/1 = 1, so t = [0 2 3 4 5].
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        InitialMoveDuration = 2 );

      verifyNumElements(testcase, zoned_data, 1)

      verifyEqual(testcase, zoned_data.Table1.XRefined, [1 2 3 4 5]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.VRefined, [0 1 1 1 0]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table1.TDerived, [0 2 3 4 5]', AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table2.DXRefined, [1 1 1 1]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table2.DTRefined, [2 1 1 1]', AbsTol=1e-12)

      verifyEqual(testcase, zoned_data.Table3.X, x')
      verifyEqual(testcase, zoned_data.Table3.V, vx')
      verifyEqual(testcase, zoned_data.Table3.TIdentified, [0 2 3 4 5]', AbsTol=1e-12)

    end  % function

    function test_1zone_3(testcase)
      %%
      % Same as test_1zone_2, but ZoneStartTime = 3 shifts all times by 3.
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        ZoneTiming = "ZoneStartTime", ...
        ZoneStartTime = 3, ...
        InitialMoveDuration = 2 );

      verifyEqual(testcase, zoned_data.Table1.TDerived, [0 2 3 4 5]' + 3, AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table2.DTRefined, [2 1 1 1]', AbsTol=1e-12)
      verifyEqual(testcase, zoned_data.Table3.TIdentified, [0 2 3 4 5]' + 3, AbsTol=1e-12)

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

    function errorcase_InvalidNumInterpPoints(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:InvalidNumInterpPoints")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          NumInterpPoints    = [100 200 300] );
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

    function errorcase_mismatchedTimingOption_ZoneStartTime(testcase)
      %%
      % ZoneStartTime is not used in "StopDuration" mode, so passing it is an error.

      verifyError(testcase, @test_target, "buildZoneData:MismatchedTimingOption")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "StopDuration", ...
          ZoneStartTime      = [0 5] );
      end  % nested function

    end  % function

    function errorcase_mismatchedTimingOption_StopDuration(testcase)
      %%
      % StopDuration is not used in "ZoneStartTime" mode, so passing it is an error.

      verifyError(testcase, @test_target, "buildZoneData:MismatchedTimingOption")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          ZoneTiming         = "ZoneStartTime", ...
          ZoneStartTime      = [0 5], ...
          StopDuration       = 1 );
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

    function errorcase_InvalidInitialMoveDuration(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:InvalidInitialMoveDuration")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition  = {[0 1 2], [2 3 4]}, ...
          SpeedProfile        = {[0 1 0], [0 1 0]}, ...
          InitialMoveDuration = [0 1 2] );
      end  % nested function

    end  % function

  end  % methods
end  % classdef
