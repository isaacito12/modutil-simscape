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


    function test_singleZone_endTime(testcase)
      %%
      % Step 4b (makima v(x) with end caps). Characterization: the zone ends at 5 + 2.2465269.
      % The moving segments 2 and 3 take 0.2779640 each, the end caps (segments 1 and 4) take
      % 0.8452995 each. This is the single-zone reference for zone 2 of
      % char_twoZones_zone2StartTime in unittest_SpeedProfile_getTimedProfile.
      % Replaces char_singleZone_endTime (Step 4a value 7.744270320, which depended on N).

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], ...
        SpeedProfile = [0 3 4 3 0], ...
        InitialTime = 5, ...
        NumInterp = 13 );

      verifyEqual(testcase, data.Table1.TDerived(end), 7.246526902956562, AbsTol=1e-9)
      verifyEqual(testcase, data.Table3.TIdentified, ...
        [5 5.845299461620737 6.123263451478281 6.401227441335825 7.246526902956562]', AbsTol=1e-9)

    end  % function

    function test_restProfile_resolutionInvariance(testcase)
      %%
      % Step 4b. The direct fix for cl-1-analysis.md, finding 3: the zone duration does not depend
      % on the resolution. With makima on v up to the rest points, v was proportional to (x - x0)
      % near a rest point, so the duration grew with N: [1.2381 1.7443 2.3817 3.6350] for
      % N = [5 13 41 401] in Step 4a. The end caps give a finite duration, the same at every N.
      % Replaces char_resolutionDependence.

      for num_interp = [5 7 13 41 401]
        data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [4 5 6 7 8], ...
          SpeedProfile = [0 3 4 3 0], ...
          NumInterp = num_interp );

        verifyEqual(testcase, data.Table1.TDerived(end), 2.246526902956562, AbsTol=1e-9)
      end  % for

    end  % function

    function test_startFromRest_exactZero(testcase)
      %%
      % The zone starts from rest if the first speed is exactly 0 (there is no threshold).
      % Characterization: the start cap takes 4 - 2*sqrt(2), and the stop cap (from 2 to 2,
      % matching the makima acceleration at x = 1) takes 0.4886.
      % Replaces test_firstSpeedEqualToThreshold_treatedAsZero (v(1) = 1e-6 with SpeedThreshold 1e-6).

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1 2], ...
        SpeedProfile = [0 2 2], ...
        InitialTime = 0, ...
        NumInterp = 3 );

      % The caps have more refined points than the grid (equally spaced in time); check the knots.
      [is_knot, knot_index] = ismembertol([0 1 2], data.Table1.XRefined, 1e-12);
      verifyTrue(testcase, all(is_knot))
      verifyEqual(testcase, data.Table1.VRefined(knot_index), [0 2 2]', AbsTol=1e-12)
      verifyEqual(testcase, data.Table1.TDerived(knot_index), [0 4-2*sqrt(2) 1.660178060989715]', AbsTol=1e-9)
      verifyEqual(testcase, data.Table3.V, [0 2 2]')

    end  % function

    function test_endSpeed_continuity(testcase)
      %%
      % Step 4b. A tiny first speed gives almost the same duration as a start from rest, because
      % the first segment is an end cap in both cases. With makima on the first segment, the
      % duration jumped at the former SpeedThreshold: 2.2465 at 1e-6, 5.3552 at 2e-6.
      % This is why no threshold is needed for the end speeds.
      data_rest = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], SpeedProfile = [0 3 4 3 0], NumInterp = 41 );

      for first_speed = [1e-12 1e-6 2e-6 1e-4]
        data_moving = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [4 5 6 7 8], SpeedProfile = [first_speed 3 4 3 0], NumInterp = 41 );

        verifyEqual(testcase, data_moving.Table1.TDerived(end), data_rest.Table1.TDerived(end), AbsTol=2*first_speed)
      end  % for

    end  % function

    function test_constantSpeed_timeEqualsDistanceOverSpeed(testcase)
      %%
      % Constant speed 2 over a distance of 10 takes 10/2 = 5, at any resolution.

      for num_interp = [2 5 101]
        data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [0 10], SpeedProfile = [2 2], NumInterp = num_interp );

        verifyEqual(testcase, data.Table1.TDerived(end), 5, AbsTol=1e-12)
      end  % for

    end  % function

    function test_startFromRest_cap(testcase)
      %%
      % Step 4b. x = [0 8], v = [0 4]: the whole zone is one end cap. It starts at v = 0, ends at
      % the specified speed 4, the speed rises monotonically, and the duration does not depend on
      % the resolution. Characterization: 5.4891. (Constant acceleration would take 4, but its
      % acceleration jumps at the start.)

      for num_interp = [2 5 101]
        data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = [0 8], SpeedProfile = [0 4], NumInterp = num_interp );

        verifyEqual(testcase, data.Table1.TDerived(end), 5.489125293076002, AbsTol=1e-9)
        verifyEqual(testcase, data.Table1.VRefined([1 end]), [0 4]', AbsTol=1e-12)
        verifyTrue(testcase, all(diff(data.Table1.VRefined) > 0))
      end  % for

    end  % function

    function test_accelerateThenBrake(testcase)
      %%
      % Step 4b. x = [0 1 2], v = [0 2 0]: two end caps, a start and a mirrored stop.
      % Each takes 1, so the zone takes 2 and the peak speed is at t = 1.

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1 2], SpeedProfile = [0 2 0], NumInterp = 41 );

      [~, k_peak] = max(data.Table1.VRefined);
      verifyEqual(testcase, data.Table1.TDerived(end), 2, AbsTol=1e-9)
      verifyEqual(testcase, data.Table1.TDerived(k_peak), 1, AbsTol=1e-9)
      verifyEqual(testcase, data.Table3.TIdentified, [0 1 2]', AbsTol=1e-9)

    end  % function

    function test_refinedTime_matchesIntegral(testcase)
      %%
      % Step 4b. On the moving segments (all but the first and the last), every refined time is
      % the integral of 1/v(x) from x(2), with v(x) the makima interpolation of the specified
      % points, derived here independently. N = 7 puts most specified points between the grid
      % points. The knots x(2) and x(end-1), where the caps end, are refined points too.
      x = 0:4;
      vx = [1 5 3 4 2];

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = x, SpeedProfile = vx, NumInterp = 7 );

      is_moving = (data.Table1.XRefined >= x(2)) & (data.Table1.XRefined <= x(end-1));
      t_expected = data.Table3.TIdentified(2) + arrayfun(@(x_end) integral( ...
        @(xi) 1 ./ interp1(x, vx, xi, "makima"), x(2), x_end, RelTol=1e-13, AbsTol=1e-14), ...
        data.Table1.XRefined(is_moving));

      % 3 grid points (4/3, 2, 8/3) and the knots 1 and 3.
      verifyEqual(testcase, nnz(is_moving), 5)
      verifyEqual(testcase, data.Table1.TDerived(is_moving), t_expected, AbsTol=1e-9)

    end  % function

    function test_passesThroughSpecifiedSpeed(testcase)
      %%
      % Step 4b. The refined speed passes through every specified (x, v) point, and on the moving
      % segments it is the makima interpolation of v(x).
      % N = 51 puts the specified points on the refined grid.
      x = 0:5;
      vx = [0 3 4 2 3 0];

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = x, SpeedProfile = vx, NumInterp = 51 );

      x_refined = data.Table1.XRefined;
      v_refined = data.Table1.VRefined;
      [is_knot, knot_index] = ismembertol(x, x_refined, 1e-12);
      verifyTrue(testcase, all(is_knot))
      verifyEqual(testcase, v_refined(knot_index), vx', AbsTol=1e-9)

      is_moving = (x_refined >= x(2)) & (x_refined <= x(end-1));
      verifyEqual(testcase, v_refined(is_moving), interp1(x, vx, x_refined(is_moving), "makima"), AbsTol=1e-12)

    end  % function

    function test_reversalSymmetry(testcase)
      %%
      % Driving the profile backwards takes the same time. makima, the grid, and the end caps
      % (the stop is the mirrored start) are all symmetric. A zone with two points is one cap from
      % its slower end, in either direction.

      for vx = {[1 5 3 4 2], [0 3 4 2 0], [1 3]}
        x = linspace(0, 4, numel(vx{1}));
        data_forward = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = x, SpeedProfile = vx{1}, NumInterp = 41 );
        data_backward = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = x, SpeedProfile = fliplr(vx{1}), NumInterp = 41 );

        verifyEqual(testcase, data_forward.Table1.TDerived(end), data_backward.Table1.TDerived(end), AbsTol=1e-9)
      end  % for

    end  % function

    function test_smoothAtEndCapJunction(testcase)
      %%
      % Step 4b. The end cap matches the speed and the acceleration of makima where it meets the
      % moving segments (x = 5 and x = 7), so v(t) has no kink there. The acceleration is
      % estimated from the refined points on both sides of the junction. The caps also start and
      % stop with zero acceleration, so the first and last refined accelerations are small.

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], SpeedProfile = [0 3 4 3 0], NumInterp = 4001 );

      v = data.Table1.VRefined;
      x_mid = (data.Table1.XRefined(1:end-1) + data.Table1.XRefined(2:end)) / 2;
      acceleration = diff(v) ./ data.Table2.DTRefined;

      for x_junction = [5 7]
        k = find(x_mid < x_junction, 1, "last");
        verifyEqual(testcase, acceleration(k+1), acceleration(k), RelTol=1e-3)
      end  % for
      verifyLessThan(testcase, abs(acceleration([1 end])), 0.2 * max(abs(acceleration)))

    end  % function

    function errorcase_negativeSpeed(testcase)
      %%
      % Step 4b. makima of x = 0:5, v = [0 6 0.3 0.3 6 0] dips below zero between x = 2 and 3
      % (minimum -0.297). This is rejected, even when no refined point falls on the dip.

      verifyError(testcase, @() mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = 0:5, SpeedProfile = [0 6 0.3 0.3 6 0], NumInterp = 6 ), ...
        "buildSingleZoneData:NegativeSpeedNotAllowed")

    end  % function

    function errorcase_interiorZeroSpeed(testcase)
      %%
      % Zero speed is allowed only at the ends of a zone. Before the check, [1 2 0 2 1] and
      % [0 2 0 2 0] gave NegativeSpeedNotAllowed (by luck), and [1 0 2] failed inside roots
      % with a non-finite input, because the zero is the inner knot of the two end caps.

      for vx = {[1 2 0 2 1], [0 2 0 2 0], [1 0 2]}
        verifyError(testcase, @() mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = 0:numel(vx{1})-1, SpeedProfile = vx{1}, NumInterp = 41 ), ...
          "buildSingleZoneData:SpeedProfileMustBePositive")
      end  % for

    end  % function

    function errorcase_zoneMustMove(testcase)
      %%
      % A zone with two points that starts and stops exactly at rest does not move.

      verifyError(testcase, @() mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1], SpeedProfile = [0 0], NumInterp = 3 ), ...
        "buildSingleZoneData:ZoneMustMove")

    end  % function

    function char_steepStart(testcase)
      %%
      % Step 4b. Characterization: x = [0 1 2], v = [0 1 30]. makima rises so steeply at x = 1
      % (sigma = 11 in solveEndCap) that the smoothest start cap overshoots to about 2.06 and
      % almost stops again (about 0.016) before it reaches v = 1 at x = 1. The speed stays
      % nonnegative, and the knots keep their specified speeds.

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [0 1 2], SpeedProfile = [0 1 30], NumInterp = 2001 );

      v_refined = data.Table1.VRefined;
      is_cap = data.Table1.XRefined <= 1;
      verifyGreaterThanOrEqual(testcase, v_refined, 0)
      [is_knot, knot_index] = ismembertol([0 1 2], data.Table1.XRefined, 1e-12);
      verifyTrue(testcase, all(is_knot))
      verifyEqual(testcase, v_refined(knot_index), [0 1 30]', AbsTol=1e-9)
      verifyEqual(testcase, max(v_refined(is_cap)), 2.059, AbsTol=1e-3)
      verifyEqual(testcase, data.Table1.TDerived(end), 1.093220, AbsTol=1e-6)

    end  % function

    function test_capPoints_equallySpacedInTime(testcase)
      %%
      % The refined points of the caps (the first and the last segments) are equally spaced in
      % time, and all refined points are at most the grid step apart in x. The points of the
      % moving segments are on the grid.
      x = [4 5 6 7 8];
      num_interp = 41;
      grid_step = (x(end) - x(1)) / (num_interp - 1);

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = x, SpeedProfile = [0 3 4 3 0], NumInterp = num_interp );  % !test-target

      x_refined = data.Table1.XRefined;
      t_refined = data.Table1.TDerived;
      for is_cap = {x_refined <= x(2), x_refined >= x(end-1)}
        dt = diff(t_refined(is_cap{1}));
        verifyGreaterThan(testcase, numel(dt), 1)
        verifyEqual(testcase, dt, dt(1) * ones(size(dt)), RelTol=1e-9)
      end  % for
      verifyLessThanOrEqual(testcase, data.Table2.DXRefined, grid_step * (1 + 1e-9))
      is_moving = (x_refined > x(2)) & (x_refined < x(end-1));
      verifyEqual(testcase, x_refined(is_moving), (5 + grid_step : grid_step : 7 - grid_step)', AbsTol=1e-12)

    end  % function

    function test_interpolatedSpeedIntegratesToPosition(testcase)
      %%
      % A lookup table interpolates v(t) between the refined points with makima (Akima). Its
      % integral reaches the refined positions: the difference is below 1 % of the grid step.
      % With the cap points equally spaced in x, it was 11 % to 37 % of the grid step, because
      % near rest such points are far apart in time.
      cases = {
        {[4 5 6 7 8], [0 3 4 3 0], 41}
        {0:5, [0 3 4 2 3 0], 51}
        {[0 8], [0 4], 9}
        {[0 1 2], [0 2 0], 21}
        };
      for case_k = 1 : numel(cases)
        [x, vx, num_interp] = cases{case_k}{:};
        data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = x, SpeedProfile = vx, NumInterp = num_interp );  % !test-target

        t_refined = data.Table1.TDerived;
        t_fine = linspace(t_refined(1), t_refined(end), 1e6)';
        x_fine = x(1) + cumtrapz(t_fine, interp1(t_refined, data.Table1.VRefined, t_fine, "makima"));
        grid_step = (x(end) - x(1)) / (num_interp - 1);
        verifyEqual(testcase, interp1(t_fine, x_fine, t_refined), data.Table1.XRefined, ...
          "Case " + case_k, AbsTol=0.01*grid_step)
      end  % for

    end  % function

    function test_specifiedTimes_regression(testcase)
      %%
      % The times at the specified points do not depend on where the refined points are: the
      % values from before the cap points were equally spaced in time.
      cases = {
        {[0 1 2 3 4], [1 5 2 3 0], 200, [0 0.30988628372271243 0.6268666730471224 1.0388759724357139 1.7407280965386525]}
        {[4 5 6 7 8], [0 3 4 3 0], 41, [0 0.84529946162073699 1.1232634514782811 1.4012274413358252 2.2465269029565622]}
        {0:5, [0 3 4 2 3 0], 51, [0 0.90238438855655223 1.1752957450333448 1.5241837581756177 1.9428186120644779 2.6186194131871043]}
        {0:4, [1 5 3 4 2], 7, [0 0.31493878520948593 0.57647888125890845 0.86474778590866808 1.1891444285368047]}
        {[0 8], [0 4], 9, [0 5.4891252930760022]}
        {[0 10], [2 2], 5, [0 5]}
        };
      for case_k = 1 : numel(cases)
        [x, vx, num_interp, t_expected] = cases{case_k}{:};
        data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
          HorizontalPosition = x, SpeedProfile = vx, NumInterp = num_interp );  % !test-target

        verifyEqual(testcase, data.Table3.TIdentified, t_expected', "Case " + case_k, AbsTol=1e-12)
        [is_knot, knot_index] = ismembertol(x([1 2 end-1 end]), data.Table1.XRefined, 1e-12);
        verifyTrue(testcase, all(is_knot), "Case " + case_k)
        verifyEqual(testcase, data.Table1.TDerived(knot_index), t_expected([1 2 end-1 end])', ...
          "Case " + case_k, AbsTol=1e-12)
      end  % for

    end  % function

    function test_noZeroDurationSegments(testcase)
      %%
      % Step 4b. Time strictly increases within a zone, also from rest. Before, the segment from
      % rest took InitialMoveDuration, and 0 made two refined points have the same time
      % (cl-1-analysis.md, finding 4).

      data = mus2.sim.SpeedProfile.buildSingleZoneData( ...
        HorizontalPosition = [4 5 6 7 8], SpeedProfile = [0 3 4 3 0], NumInterp = 401 );

      verifyTrue(testcase, all(diff(data.Table1.TDerived) > 0))

    end  % function

  end  % methods
end  % classdef
