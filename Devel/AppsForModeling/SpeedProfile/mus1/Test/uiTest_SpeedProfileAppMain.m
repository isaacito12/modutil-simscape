classdef uiTest_SpeedProfileAppMain < matlab.uitest.TestCase
  % Class-based unit test for app

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html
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
    % Functions in the Test section are the tests.
    % Before a function in this section runs, the functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    % Warnings can be displayed even when the app opens and starts working seemingly normally.
    % Make sure there is no warning when opening an app.

    function clean_launch_1(testcase)
      verifyWarningFree(testcase, @mus1.sim.SpeedProfile.SpeedProfileAppMain)
    end  % function

    %% Tests

    function test_computation_equalsGetTimedProfile(testcase)
      %%
      % The app computes the same table as getTimedProfile with the same options, in both zone
      % timing modes. Only the option of the selected mode is passed.
      options = {"HorizontalPosition", [0 1 3 4 5 7 8], "SpeedProfile", [0 2 2 0 3 3 0], ...
        "ZeroSpeedThreshold", 1e-6, "MaxStep", 1/4};

      app = mus1.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      expected = mus1.sim.SpeedProfile.getTimedProfile(options{:}, StopDuration=2);
      verifyEqual(testcase, mus1.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)

      app = mus1.sim.SpeedProfile.SpeedProfileAppMain(ZoneTiming="ZoneStartTime", ZoneStartTime="[0 5]");
      expected = mus1.sim.SpeedProfile.getTimedProfile(options{:}, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=[0 5]);
      verifyEqual(testcase, mus1.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)

    end  % function

    function test_plotsShowTheResult(testcase)
      %%
      % The two axes show v(x) and v(t) of the computed profile.
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      timed_profile = mus1.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);

      position_line = findobj(app.PositionAxesUI.MainAxes, Tag="RefinedProfile");
      time_line = findobj(app.TimeAxesUI.MainAxes, Tag="RefinedProfile");

      verifyEqual(testcase, position_line.XData(:), timed_profile.XRefined)
      verifyEqual(testcase, time_line.XData(:), timed_profile.TDerived)
      verifyEqual(testcase, time_line.YData(:), timed_profile.VRefined)
      verifyNumElements(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"), 1)

    end  % function

    function test_expressionsAreEvaluated(testcase)
      %%
      % The fields accept MATLAB expressions, as the other apps.
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain( ...
        HorizontalPosition="0:4", SpeedProfile="[0 2 2 2 0]", MaxStep="1/6");

      verifyEqual(testcase, app.ZoneData.Table3.X', 0:4)
      verifyNumElements(testcase, app.ZoneData.Table1.XRefined, 25)

    end  % function

    %% UI test

    function uitest_typeStopDuration(testcase)
      %%
      % Typing a stop duration updates the plot (auto update is on by default).
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain();
      verifyEmpty(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"))

      type(testcase, app.StopDurationUI.ValueTextUI.MainEditField, "5")

      stop_shade = findobj(app.TimeAxesUI.MainAxes, Tag="Stop");
      verifyNumElements(testcase, stop_shade, 1)
      verifyEqual(testcase, diff(stop_shade.Value), 5, AbsTol=1e-12)

    end  % function

    function uitest_chooseZoneTiming(testcase)
      %%
      % Choosing "Zone start time" uses the zone start times: zone 2 starts at t = 5.
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain(ZoneStartTime="[0 5]");

      choose(testcase, app.ZoneTimingUI.MainDropDown, "Zone start time")

      verifyEqual(testcase, app.ZoneData(2).Table1.TDerived(1), 5, AbsTol=1e-12)

    end  % function

    function uitest_updateButtonWithoutAutoUpdate(testcase)
      %%
      % With auto update off, a change takes effect only when the Update button is pressed.
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain();
      press(testcase, app.UpdateButtonUI.CheckBoxUI.MainCheckBox)

      type(testcase, app.StopDurationUI.ValueTextUI.MainEditField, "5")
      verifyEmpty(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"))

      press(testcase, app.UpdateButtonUI.ButtonUI.MainButton)
      verifyNumElements(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"), 1)

    end  % function

    function uitest_openInFigureWindow(testcase)
      %%
      % "Open in figure window" opens a new figure with both plots.
      app = mus1.sim.SpeedProfile.SpeedProfileAppMain();
      figs_before = findall(groot, Type="figure");

      app.OpenInFigureWindowUI.HyperlinkClickedCallback()

      new_fig = setdiff(findall(groot, Type="figure"), figs_before);
      verifyNumElements(testcase, new_fig, 1)
      verifyNumElements(testcase, findobj(new_fig, Type="axes"), 2)

    end  % function

  end  % methods
end  % classdef
