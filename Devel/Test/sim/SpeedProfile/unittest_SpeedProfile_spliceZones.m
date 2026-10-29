classdef unittest_SpeedProfile_spliceZones < matlab.unittest.TestCase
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

    function test_splice_removesDuplicateWithRoundoff(testcase)
      %%
      % The zone tables carry absolute times, and spliceZones shifts only x (zone 2 starts at x = 2).
      % Zone 2 starts at t = 2 + 1e-15, so its first row differs from the last row of zone 1
      % only by round-off, so it is removed: 3 + 3 - 1 = 5 rows.

      zone_1 = makeZoneTable([0 1 2], [0 1 0], [0 1 2]);
      zone_2 = makeZoneTable([0 1 2], [0 1 0], [2+1e-15 3 4]);

      result = mus2.sim.SpeedProfile.spliceZones(zone_1, zone_2);

      verifyEqual(testcase, height(result), 5)
      verifyEqual(testcase, result.XRefined, [0 1 2 3 4]', AbsTol=1e-12)
      verifyEqual(testcase, result.TDerived, [0 1 2 3 4]', AbsTol=1e-12)

    end  % function

    function test_splice_keepsDistinctRows(testcase)
      %%
      % Zone 2 starts at t = 2.001, 1e-3 after zone 1 ends. This is a real
      % difference, so both rows at x = 2 are kept. Both are at rest, so a mid row is
      % inserted between them (plan 2): 3 + 1 + 3 = 7 rows.

      zone_1 = makeZoneTable([0 1 2], [0 1 0], [0 1 2]);
      zone_2 = makeZoneTable([0 1 2], [0 1 0], [2.001 3 4]);

      result = mus2.sim.SpeedProfile.spliceZones(zone_1, zone_2);

      verifyEqual(testcase, height(result), 7)
      verifyEqual(testcase, result.XRefined, [0 1 2 2 2 3 4]', AbsTol=1e-12)
      verifyEqual(testcase, result.TDerived, [0 1 2 2.0005 2.001 3 4]', AbsTol=1e-12)

    end  % function

    function test_splice_insertsMidPoint(testcase)
      %%
      % Plan 2. Both joint rows are at rest and zone 2 starts 1 later, so a row with v = 0 is
      % inserted at the same x, halfway in time. A joint speed of 1e-13 counts as 0 (the
      % tolerance of isNearlyEqual), and the mid row gets exactly 0.

      for v_joint = [0 1e-13]
        zone_1 = makeZoneTable([0 1 2], [0 1 v_joint], [0 1 2]);
        zone_2 = makeZoneTable([0 1 2], [v_joint 1 0], [3 4 5]);

        result = mus2.sim.SpeedProfile.spliceZones(zone_1, zone_2);

        verifyEqual(testcase, height(result), 7)
        verifyEqual(testcase, result{4, :}, [2 0 2.5], AbsTol=1e-12)
        verifyEqual(testcase, result.VRefined(4), 0)
      end  % for

    end  % function

    function test_splice_noMidPointIfMoving(testcase)
      %%
      % Plan 2 covers only stops at v = 0. With joint speeds of 1 and a gap in time, the two
      % rows are kept without a mid row: 3 + 3 = 6 rows.

      zone_1 = makeZoneTable([0 1 2], [0 1 1], [0 1 2]);
      zone_2 = makeZoneTable([0 1 2], [1 1 0], [3 4 5]);

      result = mus2.sim.SpeedProfile.spliceZones(zone_1, zone_2);

      verifyEqual(testcase, height(result), 6)
      verifyEqual(testcase, result.TDerived, [0 1 2 3 4 5]', AbsTol=1e-12)

    end  % function

  end  % methods
end  % classdef

function zone_table = makeZoneTable(x, v, t)
% Create a zone table with the same variables as Table1 of buildSingleZoneData.
XRefined = x';
VRefined = v';
TDerived = t';
zone_table = table(XRefined, VRefined, TDerived);
end  % function
