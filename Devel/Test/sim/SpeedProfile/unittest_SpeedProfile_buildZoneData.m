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

      verifyError(testcase, @test_target, "buildZoneData:NegativeSpeedNotAllowed")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
          SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  5  0  ], ...
          ZeroSpeedThreshold = 1e-6, ...
          NumInterpPoints = 400, ...
          InitialTime = 0, ...
          InitialStopDuration = 0, ...
          FinalStopDuration = 0, ...
          StopDurationThreshold = 1e-6 );
      end  % nested function

    end  % function

    function test_strictascend_1(testcase)
      %%

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition = [0 50 60 70 150 200 250 300 400 500 550 600 700 750 770 800], ...
        SpeedProfile       = [0 10 10 10 30  30  30  30  30  30  20  20  20  20  10  0  ], ...
        ZeroSpeedThreshold = 1e-6, ...
        NumInterpPoints = 400, ...
        InitialTime = 0, ...
        InitialStopDuration = 0, ...
        FinalStopDuration = 0, ...
        StopDurationThreshold = 1e-6 );

      verifyTrue(testcase, issorted(zoned_data.RefinedSpeedProfile.t, "strictascend"))

    end  % function

    function test_1zone_1(testcase)
      %%
      x  = [0 1 2];
      vx = [1 1 1];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x));

      verifyEqual(testcase, zoned_data.x_specified, x)
      verifyEqual(testcase, zoned_data.vx_specified, vx)
      verifyEqual(testcase, zoned_data.t_identified,  [0 1 2])
      verifyEqual(testcase, zoned_data.xt_identified, [0 1 2])
      verifyEqual(testcase, zoned_data.vt_identified, [1 1 1])

      verifyEqual(testcase, zoned_data.PositionInTime.t, [0 1 2]')
      verifyEqual(testcase, zoned_data.PositionInTime.x, [0 1 2]')

      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.x, [0 1 2]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.v, [1 1 1]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.t, [0 1 2]')

    end  % function

    function test_1zone_2(testcase)
      %%
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        InitialTime = 0, ...
        InitialStopDuration = 0, ...
        FinalStopDuration = 0 );

      verifyEqual(testcase, zoned_data.x_specified, x)
      verifyEqual(testcase, zoned_data.vx_specified, vx)

      verifyEqual(testcase, zoned_data.t_identified,  [0   2 3 4   6])
      verifyEqual(testcase, zoned_data.xt_identified, [1   2 3 4   5])
      verifyEqual(testcase, zoned_data.vt_identified, [0.5 1 1 0.5 0])

      verifyEqual(testcase, zoned_data.PositionInTime.t, [0 2 3 4 6]')
      verifyEqual(testcase, zoned_data.PositionInTime.x, [1 2 3 4 5]')

      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.x, [1   2 3 4   5]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.v, [0.5 1 1 0.5 0]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.t, [0   2 3 4   6]')

    end  % function

    function test_1zone_3(testcase)
      %%
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        InitialTime = 3, ...
        InitialStopDuration = 2, ...
        FinalStopDuration = 1 );

      verifyEqual(testcase, zoned_data.x_specified, x)
      verifyEqual(testcase, zoned_data.vx_specified, vx)

      verifyEqual(testcase, zoned_data.t_identified,  [0   2 3 4   6] + 3 + 2)
      verifyEqual(testcase, zoned_data.xt_identified, [1   2 3 4   5])
      verifyEqual(testcase, zoned_data.vt_identified, [0.5 1 1 0.5 0])

      verifyEqual(testcase, zoned_data.PositionInTime.t, [3 4 5 7 8 9 11 11.5 12]')
      verifyEqual(testcase, zoned_data.PositionInTime.x, [1 1 1 2 3 4 5  5    5 ]')

      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.x, [1 1 1   2 3 4   5  5    5]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.v, [0 0 0.5 1 1 0.5 0  0    0]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.t, [3 4 5   7 8 9   11 11.5 12]')

    end  % function

    function test_1zone_4(testcase)
      %%
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        InitialTime = 3, ...
        InitialStopDuration = 2, ...
        FinalStopDuration = 0 );

      verifyEqual(testcase, zoned_data.x_specified, x)
      verifyEqual(testcase, zoned_data.vx_specified, vx)

      verifyEqual(testcase, zoned_data.t_identified,  [0   2 3 4   6] + 3 + 2)
      verifyEqual(testcase, zoned_data.xt_identified, [1   2 3 4   5])
      verifyEqual(testcase, zoned_data.vt_identified, [0.5 1 1 0.5 0])

      verifyEqual(testcase, zoned_data.PositionInTime.t, [3 4 5 7 8 9 11]')
      verifyEqual(testcase, zoned_data.PositionInTime.x, [1 1 1 2 3 4 5 ]')

      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.x, [1 1 1   2 3 4   5 ]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.v, [0 0 0.5 1 1 0.5 0 ]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.t, [3 4 5   7 8 9   11]')

    end  % function

    function test_1zone_5(testcase)
      %%
      x  = [1 2 3 4 5];
      vx = [0 1 1 1 0];

      zoned_data = mus1.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, NumInterpPoints=numel(x), ...
        InitialTime = 3, ...
        InitialStopDuration = 0, ...
        FinalStopDuration = 1 );

      verifyEqual(testcase, zoned_data.x_specified, x)
      verifyEqual(testcase, zoned_data.vx_specified, vx)

      verifyEqual(testcase, zoned_data.t_identified,  [0   2 3 4   6] + 3)
      verifyEqual(testcase, zoned_data.xt_identified, [1   2 3 4   5])
      verifyEqual(testcase, zoned_data.vt_identified, [0.5 1 1 0.5 0])

      verifyEqual(testcase, zoned_data.PositionInTime.t, [3 5 6 7 9 9.5 10]')
      verifyEqual(testcase, zoned_data.PositionInTime.x, [1 2 3 4 5 5   5 ]')

      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.x, [1   2 3 4   5  5   5 ]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.v, [0.5 1 1 0.5 0  0   0 ]')
      verifyEqual(testcase, zoned_data.RefinedSpeedProfile.t, [3   5 6 7   9  9.5 10]')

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

    function errorcase_InvalidInitialTime(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:InvalidInitialTime")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          InitialTime        = [0 1 2] );
      end  % nested function

    end  % function

    function errorcase_InvalidInitialStopDuration(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:InvalidInitialStopDuration")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition  = {[0 1 2], [2 3 4]}, ...
          SpeedProfile        = {[0 1 0], [0 1 0]}, ...
          InitialStopDuration = [0 1 2] );
      end  % nested function

    end  % function

    function errorcase_InvalidFinalStopDuration(testcase)
      %%

      verifyError(testcase, @test_target, "buildZoneData:InvalidFinalStopDuration")
      function test_target()
        mus1.sim.SpeedProfile.buildZoneData( ...
          HorizontalPosition = {[0 1 2], [2 3 4]}, ...
          SpeedProfile       = {[0 1 0], [0 1 0]}, ...
          FinalStopDuration  = [0 1 2] );
      end  % nested function

    end  % function

  end  % methods
end  % classdef
