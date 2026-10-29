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
      % Regression test for cl-1-analysis.md, finding 1. Before Step 2, InitialTime = [0 5] added
      % 5 to the end time of zone 1. StopDuration = 5 now states this explicitly.
      % Zone 1, x = 0:4 and v = [0 2 2 2 0], takes 1 + 1/2 + 1/2 + 1 = 3 (Step 4b: constant
      % speed on the middle segments, and end caps that meet a flat makima at both ends), so
      % zone 2 starts at 3 + 5 = 8.
      % Updated in Step 4b. Before: 4.1128 and 9.1128 (Step 4a), 3.8195 and 8.8195 (rule L).
      % Plan 2: the stop also has a mid row at (3 + 8)/2 = 5.5.

      timed_profile = getTwoZoneProfile(StopDuration = 5);

      t_at_junction = timed_profile.TDerived(abs(timed_profile.XRefined - 4) < 1e-12);

      verifyEqual(testcase, t_at_junction, [3; 5.5; 8], AbsTol=1e-12)

    end  % function

    function test_zone1StartsAtZero(testcase)
      %%
      % With the default ZoneTiming = "StopDuration", zone 1 starts at t = 0.

      timed_profile = getTwoZoneProfile();

      verifyEqual(testcase, timed_profile.TDerived(1), 0, AbsTol=1e-12)

    end  % function

    function test_zone1StartsAtZoneStartTime(testcase)
      %%
      % ZoneStartTime(1) sets the start time of zone 1.

      timed_profile = getTwoZoneProfile(ZoneTiming = "ZoneStartTime", ZoneStartTime = [3 20]);

      verifyEqual(testcase, timed_profile.TDerived(1), 3, AbsTol=1e-12)

    end  % function

    function test_backToBackZones_noGap(testcase)
      %%
      % With the defaults (StopDuration = 0), zone 2 starts when zone 1 ends. Its first row
      % duplicates the last row of zone 1, so it is removed: one row less than the two zones.

      timed_profile = getTwoZoneProfile();
      zone_1 = getZone1Profile();

      is_junction = abs(timed_profile.XRefined - 4) < 1e-12;

      verifyEqual(testcase, height(timed_profile), height(zone_1) + height(getZone2Profile()) - 1)
      verifyEqual(testcase, nnz(is_junction), 1)
      verifyEqual(testcase, timed_profile.TDerived(is_junction), zone_1.TDerived(end), AbsTol=1e-12)

    end  % function

    function test_stopBetweenZones(testcase)
      %%
      % StopDuration = 5: the vehicle rests at x = 4 for 5 s. Both rows at x = 4 are kept, and
      % a mid row is inserted halfway between them (plan 2), so one row more than the two zones.
      % All three have v = 0, and they are 2.5 apart.

      timed_profile = getTwoZoneProfile(StopDuration = 5);

      is_junction = abs(timed_profile.XRefined - 4) < 1e-12;

      verifyEqual(testcase, height(timed_profile), height(getZone1Profile()) + height(getZone2Profile()) + 1)
      verifyEqual(testcase, timed_profile.VRefined(is_junction), [0; 0; 0])
      verifyEqual(testcase, diff(timed_profile.TDerived(is_junction)), [2.5; 2.5], AbsTol=1e-12)

    end  % function

    function test_stopDuration_scalarAppliesToEveryGap(testcase)
      %%
      % Three zones: a scalar StopDuration gives the same result as one value per gap.
      % The three zones have the same rows as the zones alone; each of the 2 stops adds a mid
      % row.
      x  = 0:12;
      vx = [0 2 2 2 0 3 4 3 0 1 1 1 0];

      timed_scalar = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = x, SpeedProfile = vx, ...
        MaxStep = 1/6, StopDuration = 2 );
      timed_vector = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = x, SpeedProfile = vx, ...
        MaxStep = 1/6, StopDuration = [2 2] );

      verifyEqual(testcase, timed_scalar, timed_vector)
      num_zone_rows = 0;
      for zone_x = {0:4, 4:8, 8:12}
        zone_alone = mus2.sim.SpeedProfile.getTimedProfile( ...
          HorizontalPosition = zone_x{1}, SpeedProfile = vx(zone_x{1} + 1), MaxStep = 1/6 );
        num_zone_rows = num_zone_rows + height(zone_alone);
      end  % for
      verifyEqual(testcase, height(timed_scalar), num_zone_rows + 2)

    end  % function

    function test_absoluteZoneStart(testcase)
      %%
      % ZoneStartTime = [0 20]: zone 2 starts exactly at t = 20, and the vehicle rests at x = 4
      % from the end of zone 1 until then. The mid row of the stop is halfway (plan 2).

      timed_profile = getTwoZoneProfile(ZoneTiming = "ZoneStartTime", ZoneStartTime = [0 20]);
      zone_1 = getZone1Profile();

      is_junction = abs(timed_profile.XRefined - 4) < 1e-12;

      t_end_1 = zone_1.TDerived(end);
      verifyEqual(testcase, timed_profile.VRefined(is_junction), [0; 0; 0])
      verifyEqual(testcase, timed_profile.TDerived(is_junction), [t_end_1; (t_end_1 + 20)/2; 20], AbsTol=1e-12)

    end  % function

    function test_bothTimingOptions_onlySelectedUsed(testcase)
      %%
      % A caller can pass both StopDuration and ZoneStartTime; ZoneTiming selects which is used.

      by_stop = getTwoZoneProfile(StopDuration = 5);
      by_start = getTwoZoneProfile(ZoneTiming = "ZoneStartTime", ZoneStartTime = [0 20]);

      verifyEqual(testcase, ...
        getTwoZoneProfile(ZoneTiming = "StopDuration", StopDuration = 5, ZoneStartTime = [0 20]), by_stop)
      verifyEqual(testcase, ...
        getTwoZoneProfile(ZoneTiming = "ZoneStartTime", StopDuration = 5, ZoneStartTime = [0 20]), by_start)
      verifyNotEqual(testcase, by_stop, by_start)

    end  % function

    function test_splittingInvariance(testcase)
      %%
      % Key test for the confusing plot (cl-1-analysis.md, finding 1): the zone-2 rows of the
      % two-zone result equal the standalone run of zone 2, shifted by the zone-2 start time.
      % Only the rows after the junction (x > 4) are compared, because the junction row of zone 2
      % is removed when the zones are back to back. A single scalar MaxStep is enough for this
      % (Step 3, option C): the caller does not need to give a resolution per zone.
      zone_1 = getZone1Profile();
      zone_2 = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = 4:8, SpeedProfile = [0 3 4 3 0], MaxStep = 1/6 );

      t_end_1 = zone_1.TDerived(end);
      cases = { ...
        {},                                                     t_end_1; ...
        {"StopDuration", 5},                                    t_end_1 + 5; ...
        {"ZoneTiming", "ZoneStartTime", "ZoneStartTime", [0 20]}, 20 };

      for case_k = 1 : height(cases)
        timed_profile = getTwoZoneProfile(cases{case_k, 1}{:});
        t_start_2 = cases{case_k, 2};

        actual   = timed_profile(timed_profile.XRefined > 4 + 1e-12, :);
        expected = zone_2(zone_2.XRefined > 4 + 1e-12, :);

        verifyEqual(testcase, actual.XRefined, expected.XRefined, AbsTol=1e-12)
        verifyEqual(testcase, actual.VRefined, expected.VRefined, AbsTol=1e-12)
        verifyEqual(testcase, actual.TDerived - t_start_2, expected.TDerived, AbsTol=1e-12)
      end  % for

    end  % function

    function test_originalComplaint_twoZoneMatchesSingleZone(testcase)
      %%
      % Regression test for the original complaint (cl-1-analysis.md): in
      % Validation_SpeedProfile_3_getTimedProfile_1_1_live, zone 2 of the two-zone profile
      % started later than the single-zone profile that should match it.
      % The inputs are those of the validation script. The zones are not back to back
      % (zone 1 ends before t = 5), so the junction row of zone 2 is kept and all its rows are compared.
      x  = [0 1 3 4 5 7 8];
      vx = [0 2 2 0 3 3 0];

      two_zones = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = x, SpeedProfile = vx, MaxStep = 1/4, ...
        ZoneTiming = "ZoneStartTime", ZoneStartTime = [0 5] );
      single_zone = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = x(4:end), SpeedProfile = vx(4:end), MaxStep = 1/4, ...
        ZoneTiming = "ZoneStartTime", ZoneStartTime = 5 );

      actual = two_zones(two_zones.TDerived >= 5, :);

      verifyEqual(testcase, height(actual), height(single_zone))
      verifyEqual(testcase, actual.XRefined, single_zone.XRefined, AbsTol=1e-12)
      verifyEqual(testcase, actual.VRefined, single_zone.VRefined, AbsTol=1e-12)
      verifyEqual(testcase, actual.TDerived, single_zone.TDerived, AbsTol=1e-12)

    end  % function

    function test_timeMonotonic(testcase)
      %%
      % Time never decreases, in either mode.

      verifyTrue(testcase, all(diff(getTwoZoneProfile().TDerived) >= 0))
      verifyTrue(testcase, all(diff(getTwoZoneProfile(StopDuration = 5).TDerived) >= 0))
      verifyTrue(testcase, all(diff(getTwoZoneProfile( ...
        ZoneTiming = "ZoneStartTime", ZoneStartTime = [0 20]).TDerived) >= 0))

    end  % function

    function test_midPoint_makimaFlatDuringStop(testcase)
      %%
      % Plan 2, key property: with the mid row, makima on v(t) stays exactly 0 during the stop,
      % because three equal speeds in a row give zero makima slopes at all three. With only the two
      % rows at the ends of the stop, makima dipped to -1.171.

      cases = { {"StopDuration", 5}, {"ZoneTiming", "ZoneStartTime", "ZoneStartTime", [0 20]} };

      for case_k = 1 : numel(cases)
        timed_profile = getTwoZoneProfile(cases{case_k}{:});
        t_stop = timed_profile.TDerived(abs(timed_profile.XRefined - 4) < 1e-12);

        tq = linspace(t_stop(1), t_stop(end), 1001);
        vq = interp1(timed_profile.TDerived, timed_profile.VRefined, tq, "makima");

        verifyEqual(testcase, vq, zeros(size(tq)), AbsTol=1e-12)
      end  % for

    end  % function

    function test_noMidPoint_nonzeroJointSpeed(testcase)
      %%
      % Plan 2 covers only stops at v = 0. If the joint speed is not 0, the two rows are kept
      % without a mid row, as before (out of scope: the position does not change during the gap).
      % So the rows are those of the two zones.

      timed_profile = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = {0:4, 4:8}, SpeedProfile = {[0 2 2 2 2], [2 2 3 2 0]}, ...
        MaxStep = 1/6, StopDuration = 5 );
      zone_1 = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = 0:4, SpeedProfile = [0 2 2 2 2], MaxStep = 1/6 );
      zone_2 = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition = 4:8, SpeedProfile = [2 2 3 2 0], MaxStep = 1/6 );

      is_junction = abs(timed_profile.XRefined - 4) < 1e-12;

      verifyEqual(testcase, height(timed_profile), height(zone_1) + height(zone_2))
      verifyEqual(testcase, timed_profile.VRefined(is_junction), [2; 2], AbsTol=1e-12)
      verifyEqual(testcase, diff(timed_profile.TDerived(is_junction)), 5, AbsTol=1e-12)

    end  % function

    function test_negativeRoundOff_sameAsZero(testcase)
      %%
      % Speeds below ZeroSpeedThreshold in magnitude, including negative round-off, give the
      % same profile as exact zeros: -1e-17 inside the profile is a stop, and at the start it
      % is a start from rest.
      cases = { ...
        [0 2 -1e-17 2 0], [0 2 0 2 0]; ...
        [-1e-17 2 2 2 0], [0 2 2 2 0] };

      for case_k = 1 : height(cases)
        actual = mus2.sim.SpeedProfile.getTimedProfile( ...
          HorizontalPosition = 0:4, SpeedProfile = cases{case_k, 1}, MaxStep = 1/6 );
        expected = mus2.sim.SpeedProfile.getTimedProfile( ...
          HorizontalPosition = 0:4, SpeedProfile = cases{case_k, 2}, MaxStep = 1/6 );

        verifyEqual(testcase, actual, expected)
      end  % for

    end  % function

    function errorcase_negativeStopDuration(testcase)
      %%
      % A negative StopDuration is rejected by the arguments block of the public API,
      % not deep inside the call chain.

      verifyError(testcase, @test_target, "MATLAB:validators:mustBeNonnegative")
      function test_target()
        getTwoZoneProfile(StopDuration = -1);
      end  % nested function

    end  % function

    function errorcase_invalidZoneTiming(testcase)
      %%
      % ZoneTiming accepts only "StopDuration" and "ZoneStartTime".

      verifyError(testcase, @test_target, "MATLAB:validators:mustBeMember")
      function test_target()
        getTwoZoneProfile(ZoneTiming = "InitialTime");
      end  % nested function

    end  % function

  end  % methods
end  % classdef

function timed_profile = getTwoZoneProfile(varargin)
% Two zones: x = 0..4 and x = 4..8, joined at x = 4 where v = 0.
% MaxStep = 1/6 gives a grid of 4/(1/6) + 1 = 25 points per zone; the caps add points.
% The name=value syntax cannot be used before varargin{:}.
timed_profile = mus2.sim.SpeedProfile.getTimedProfile( ...
  "HorizontalPosition", 0:8, ...
  "SpeedProfile", [0 2 2 2 0 3 4 3 0], ...
  "MaxStep", 1/6, ...
  varargin{:} );
end  % function

function timed_profile = getZone1Profile()
% Standalone run of zone 1 of getTwoZoneProfile.
timed_profile = mus2.sim.SpeedProfile.getTimedProfile( ...
  HorizontalPosition = 0:4, ...
  SpeedProfile = [0 2 2 2 0], ...
  MaxStep = 1/6 );
end  % function

function timed_profile = getZone2Profile()
% Standalone run of zone 2 of getTwoZoneProfile.
timed_profile = mus2.sim.SpeedProfile.getTimedProfile( ...
  HorizontalPosition = 4:8, ...
  SpeedProfile = [0 3 4 3 0], ...
  MaxStep = 1/6 );
end  % function
