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
      verifyWarningFree(testcase, @mus2.sim.SpeedProfile.SpeedProfileAppMain)
    end  % function

    function clean_launch_2(testcase)
      verifyWarningFree(testcase, @mus2_SpeedProfileApp)
    end  % function

    %% Tests

    function test_computation_equalsGetTimedProfile(testcase)
      %%
      % The app computes the same table as getTimedProfile with the same options, in both zone
      % timing modes. Only the option of the selected mode is passed.
      options = {"HorizontalPosition", [0 1 3 4 5 7 8], "SpeedProfile", [0 2 2 0 3 3 0], ...
        "ZeroSpeedThreshold", 1e-6, "MaxStep", 1/4};

      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      expected = mus2.sim.SpeedProfile.getTimedProfile(options{:}, StopDuration=2);
      verifyEqual(testcase, mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)

      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(ZoneTiming="ZoneStartTime", ZoneStartTime="[0 5]");
      expected = mus2.sim.SpeedProfile.getTimedProfile(options{:}, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=[0 5]);
      verifyEqual(testcase, mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)

    end  % function

    function test_plotsShowTheResult(testcase)
      %%
      % The two axes show v(x) and v(t) of the computed profile.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);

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
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        HorizontalPosition="0:4", SpeedProfile="[0 2 2 2 0]", MaxStep="1/6");

      verifyEqual(testcase, app.ZoneData.Table3.X', 0:4)
      % The same refined points as with the evaluated numbers. (The grid has 4/(1/6) + 1 = 25
      % points; the first and the last segments add points equally spaced in time.)
      expected = mus2.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=0:4, SpeedProfile=[0 2 2 2 0], MaxStep=1/6);
      verifyEqual(testcase, app.ZoneData.Table1.XRefined, expected.Table1.XRefined)

    end  % function

    function test_derivedValues(testcase)
      %%
      % Number of zones, zone start and end times, and total time of the computed profile.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      t_start = arrayfun(@(zone) zone.Table1.TDerived(1), app.ZoneData);
      t_end = arrayfun(@(zone) zone.Table1.TDerived(end), app.ZoneData);

      verifyEqual(testcase, app.NumberOfZonesUI.MainDoubleValue, 2)
      verifyEqual(testcase, app.ZoneStartTimesUI.MainDoubleValue, t_start, AbsTol=1e-4)
      verifyEqual(testcase, app.ZoneEndTimesUI.MainDoubleValue, t_end, AbsTol=1e-4)
      verifyEqual(testcase, app.TotalTimeUI.MainDoubleValue, t_end(end), AbsTol=1e-4)
      verifyEqual(testcase, t_start(2) - t_end(1), 2, AbsTol=1e-12)
      verifyEqual(testcase, statusText(app), "OK")

      % Summary of the joined profile. The positions run from 0 to 8, and the stop of 2 is
      % part of the total time, so the average speed is 8 / total time.
      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);
      verifyEqual(testcase, app.NumberOfTimePointsUI.MainDoubleValue, height(timed_profile))
      verifyEqual(testcase, app.MaxSpeedUI.MainDoubleValue, max(timed_profile.VRefined), AbsTol=1e-4)
      verifyEqual(testcase, app.AverageSpeedUI.MainDoubleValue, 8 / t_end(end), AbsTol=1e-4)

    end  % function

    function test_derivedParametersWithManyPoints(testcase)
      %%
      % A small MaxStep gives thousands of time points. Only the summary is shown, so the
      % texts stay short.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(MaxStep="1e-3");
      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);

      verifyEqual(testcase, statusText(app), "OK")
      verifyGreaterThan(testcase, height(timed_profile), 1000)
      verifyEqual(testcase, app.NumberOfTimePointsUI.MainDoubleValue, height(timed_profile))
      summary_uis = [app.NumberOfTimePointsUI, app.MaxSpeedUI, app.AverageSpeedUI];
      verifyLessThan(testcase, max(strlength([summary_uis.ValueText])), 20)

    end  % function

    function test_derivedParametersHeading(testcase)
      %%
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      label_uis = findall(app.Window.MainFigure, "-isa", "mus2.AppUtil.Component.Label");
      label_texts = string({label_uis.Text});

      verifyEqual(testcase, nnz(label_texts == "\textbf{Derived parameters}"), 1)
      verifyFalse(testcase, any(label_texts == "\textbf{Derived values}"))

    end  % function

    function test_statusArea(testcase)
      %%
      % The status is a read-only text area (its text can be selected) under a "Status" heading.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      label_uis = findall(app.Window.MainFigure, "-isa", "mus2.AppUtil.Component.Label");

      verifyEqual(testcase, nnz(string({label_uis.Text}) == "\textbf{Status}"), 1)
      verifyClass(testcase, app.StatusUI, "mus2.AppUtil.Component.TextArea")
      verifyEqual(testcase, string(app.StatusUI.MainTextArea.Editable), "off")
      verifyEqual(testcase, string(app.StatusUI.MainTextArea.Placeholder), "")
      verifyEqual(testcase, app.StatusUI.ValueString, "OK")

    end  % function

    function test_errorAtLaunch_appStaysOpen(testcase)
      %%
      % An error at launch is shown in the status area; the app opens without a plot.
      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        ZoneTiming="ZoneStartTime", ZoneStartTime="[0 5 9]"));

      verifyTrue(testcase, isvalid(app.Window.MainFigure))
      verifyEqual(testcase, statusText(app), ...
        "ZoneStartTime must be a vector whose length is the number of zones.")
      verifyEmpty(testcase, app.ZoneData)
      verifyEmpty(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="RefinedProfile"))

    end  % function

    %% UI test

    function uitest_derivedParametersFollowUpdate(testcase)
      %%
      % The summary of the joined profile follows a new result.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      num_points = app.NumberOfTimePointsUI.MainDoubleValue;

      type(testcase, app.MaxStepUI.ValueTextUI.MainEditField, "1/8")

      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);
      verifyGreaterThan(testcase, app.NumberOfTimePointsUI.MainDoubleValue, num_points)
      verifyEqual(testcase, app.NumberOfTimePointsUI.MainDoubleValue, height(timed_profile))
      verifyEqual(testcase, app.MaxSpeedUI.MainDoubleValue, max(timed_profile.VRefined), AbsTol=1e-4)

    end  % function

    function uitest_zoneTimingSwitchesTimingField(testcase)
      %%
      % Only the checkbox icon of the timing field of the selected zone timing is checked.
      % Both timing fields stay editable.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      stop_duration_field = app.StopDurationUI.ValueTextUI.MainEditField;
      zone_start_time_field = app.ZoneStartTimeUI.ValueTextUI.MainEditField;

      verifyEqual(testcase, app.StopDurationUI.AlertIconMode, "checkbox")
      verifyEqual(testcase, app.ZoneStartTimeUI.AlertIconMode, "checkbox")

      verifyEqual(testcase, string(stop_duration_field.Editable), "on")
      verifyEqual(testcase, string(zone_start_time_field.Editable), "on")
      verifyTimingCheckbox(testcase, app.StopDurationUI, true)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, false)

      choose(testcase, app.ZoneTimingUI.MainDropDown, "Zone start time")
      verifyEqual(testcase, string(stop_duration_field.Editable), "on")
      verifyEqual(testcase, string(zone_start_time_field.Editable), "on")
      verifyTimingCheckbox(testcase, app.StopDurationUI, false)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)

      choose(testcase, app.ZoneTimingUI.MainDropDown, "Stop duration")
      verifyEqual(testcase, string(stop_duration_field.Editable), "on")
      verifyEqual(testcase, string(zone_start_time_field.Editable), "on")
      verifyTimingCheckbox(testcase, app.StopDurationUI, true)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, false)

    end  % function

    function uitest_unselectedTimingFieldIsIgnored(testcase)
      %%
      % The timing field of the unselected zone timing can be edited, but it does not change
      % the result, and an invalid text in it is not reported in the status area.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      zone_data = app.ZoneData;
      total_time = app.TotalTimeUI.ValueText;

      type(testcase, app.ZoneStartTimeUI.ValueTextUI.MainEditField, "[0 9]")
      verifyEqual(testcase, app.ZoneStartTimeUI.ValueText, "[0 9]")
      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, app.TotalTimeUI.ValueText, total_time)
      verifyEqual(testcase, statusText(app), "OK")

      % The error icon of the unselected field still shows the invalid text.
      type(testcase, app.ZoneStartTimeUI.ValueTextUI.MainEditField, "0-")
      verifyTrue(testcase, app.ZoneStartTimeUI.hasError)
      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, statusText(app), "OK")

      % The value prepared in the unselected field is used after switching the zone timing.
      type(testcase, app.ZoneStartTimeUI.ValueTextUI.MainEditField, "[0 9]")
      choose(testcase, app.ZoneTimingUI.MainDropDown, "Zone start time")
      verifyEqual(testcase, app.ZoneStartTimesUI.ValueText, "[0, 9]")
      verifyEqual(testcase, statusText(app), "OK")

    end  % function

    function uitest_zoneTimingCheckedAtLaunch(testcase)
      %%
      % The ZoneTiming option at launch decides which checkbox icon is checked.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(ZoneTiming="ZoneStartTime", ZoneStartTime="[0 5]");

      verifyTimingCheckbox(testcase, app.StopDurationUI, false)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)

    end  % function

    function uitest_errorKeepsLastResult(testcase)
      %%
      % makima of v = [0 6 0.3 0.3 6 0] dips below zero, so getTimedProfile errors. The message
      % is shown in the status area, and the plots and the derived values keep the last result.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        HorizontalPosition="0:5", SpeedProfile="[0 2 2 2 2 0]");
      zone_data = app.ZoneData;
      line_x = findobj(app.TimeAxesUI.MainAxes, Tag="RefinedProfile").XData;
      total_time = app.TotalTimeUI.ValueText;

      type(testcase, app.SpeedProfileUI.ValueTextUI.MainEditField, "[0 6 0.3 0.3 6 0]")

      verifySubstring(testcase, statusText(app), "negative speed")
      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="RefinedProfile").XData, line_x)
      verifyEqual(testcase, app.TotalTimeUI.ValueText, total_time)

      type(testcase, app.SpeedProfileUI.ValueTextUI.MainEditField, "[0 3 3 3 3 0]")
      verifyEqual(testcase, statusText(app), "OK")

    end  % function

    function uitest_invalidTextKeepsLastResult(testcase)
      %%
      % A text that cannot be evaluated: DoubleValueUI shows its alert icon next to the field and
      % does not call the app (so the status area is not changed yet), and the last result is
      % kept. The next update, here with the Update button, reports the field by name instead of
      % silently using its last valid value.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      zone_data = app.ZoneData;

      type(testcase, app.HorizontalPositionUI.ValueTextUI.MainEditField, "abc")

      verifyTrue(testcase, app.HorizontalPositionUI.hasError)
      verifyEqual(testcase, app.ZoneData, zone_data)

      % The Update button is enabled only when auto update is off.
      press(testcase, app.UpdateButtonUI.CheckBoxUI.MainCheckBox)
      press(testcase, app.UpdateButtonUI.ButtonUI.MainButton)
      verifyEqual(testcase, statusText(app), "Invalid value: Horizontal position")
      verifyEqual(testcase, app.ZoneData, zone_data)

    end  % function

    function uitest_openInFigureWindowWithError(testcase)
      %%
      % With an error, "Open in figure window" shows the error and opens no figure.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        ZoneTiming="ZoneStartTime", ZoneStartTime="[0 5 9]");
      figs_before = findall(groot, Type="figure");

      app.OpenInFigureWindowUI.HyperlinkClickedCallback()

      verifyEmpty(testcase, setdiff(findall(groot, Type="figure"), figs_before))
      verifySubstring(testcase, statusText(app), "ZoneStartTime")

    end  % function

    function uitest_typeStopDuration(testcase)
      %%
      % Typing a stop duration updates the plot (auto update is on by default).
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      verifyEmpty(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"))

      type(testcase, app.StopDurationUI.ValueTextUI.MainEditField, "5")

      stop_shade = findobj(app.TimeAxesUI.MainAxes, Tag="Stop");
      verifyNumElements(testcase, stop_shade, 1)
      verifyEqual(testcase, diff(stop_shade.Value), 5, AbsTol=1e-12)

    end  % function

    function uitest_clickTimingIconSelectsZoneTiming(testcase)
      %%
      % Clicking the checkbox icon of a timing field selects its zone timing, as the drop down.
      % Clicking the icon of the selected zone timing does nothing.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(ZoneStartTime="[0 5]");
      verifyEqual(testcase, string(app.StopDurationUI.AlertUI.MainImage.Tooltip), "Select")
      verifyEqual(testcase, string(app.ZoneStartTimeUI.AlertUI.MainImage.Tooltip), "Select")

      press(testcase, app.ZoneStartTimeUI.AlertUI.MainImage)
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyTimingCheckbox(testcase, app.StopDurationUI, false)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)
      verifyEqual(testcase, app.ZoneData(2).Table1.TDerived(1), 5, AbsTol=1e-12)
      verifyEqual(testcase, string(app.ZoneStartTimeUI.AlertUI.MainImage.Tooltip), "Select")

      % The same result as choosing it in the drop down.
      app_dropdown = mus2.sim.SpeedProfile.SpeedProfileAppMain(ZoneStartTime="[0 5]");
      choose(testcase, app_dropdown.ZoneTimingUI.MainDropDown, "Zone start time")
      verifyEqual(testcase, app.ZoneData, app_dropdown.ZoneData)

      zone_data = app.ZoneData;
      press(testcase, app.ZoneStartTimeUI.AlertUI.MainImage)
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)
      verifyEqual(testcase, app.ZoneData, zone_data)

      press(testcase, app.StopDurationUI.AlertUI.MainImage)
      verifyEqual(testcase, app.ZoneTimingUI.Value, "StopDuration")
      verifyTimingCheckbox(testcase, app.StopDurationUI, true)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, false)

    end  % function

    function uitest_invalidTimingFieldShowsErrorIcon(testcase)
      %%
      % On an invalid value, the icon shows the error (with its own tooltip and copy action)
      % instead of the checkbox, so it does not select the zone timing.
      % The icon is not pressed here: that would copy the message to the user's clipboard.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();

      type(testcase, app.ZoneStartTimeUI.ValueTextUI.MainEditField, "[0 5")

      [~, name, ext] = fileparts(app.ZoneStartTimeUI.AlertUI.ImageSource);
      verifyEqual(testcase, string(name) + ext, "mus-icon-error.svg")
      verifyNotEqual(testcase, string(app.ZoneStartTimeUI.AlertUI.MainImage.Tooltip), "Select")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "StopDuration")

      % Fixing the value restores the checkbox and its "Select" tooltip.
      type(testcase, app.ZoneStartTimeUI.ValueTextUI.MainEditField, "[0 5]")
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, false)
      verifyEqual(testcase, string(app.ZoneStartTimeUI.AlertUI.MainImage.Tooltip), "Select")

    end  % function

    function uitest_chooseZoneTiming(testcase)
      %%
      % Choosing "Zone start time" uses the zone start times: zone 2 starts at t = 5.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(ZoneStartTime="[0 5]");

      choose(testcase, app.ZoneTimingUI.MainDropDown, "Zone start time")

      verifyEqual(testcase, app.ZoneData(2).Table1.TDerived(1), 5, AbsTol=1e-12)

    end  % function

    function uitest_updateButtonWithoutAutoUpdate(testcase)
      %%
      % With auto update off, a change takes effect only when the Update button is pressed.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      press(testcase, app.UpdateButtonUI.CheckBoxUI.MainCheckBox)

      type(testcase, app.StopDurationUI.ValueTextUI.MainEditField, "5")
      verifyEmpty(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"))

      press(testcase, app.UpdateButtonUI.ButtonUI.MainButton)
      verifyNumElements(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"), 1)

    end  % function

    function uitest_openInFigureWindow(testcase)
      %%
      % "Open in figure window" opens a new figure with both plots.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      figs_before = findall(groot, Type="figure");

      app.OpenInFigureWindowUI.HyperlinkClickedCallback()

      new_fig = setdiff(findall(groot, Type="figure"), figs_before);
      verifyNumElements(testcase, new_fig, 1)
      verifyNumElements(testcase, findobj(new_fig, Type="axes"), 2)

    end  % function

    %% Parameters from the base workspace ("Get")

    function uitest_getLoadsSampleParams(testcase)
      %%
      % "Get" loads all fields of the sample parameters. Each field refers to the base workspace.
      evalin("base", "run(""" + sampleParamsFile() + """)")
      params = evalin("base", "SpeedParams");
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      verifyEqual(testcase, string(app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "off")

      type(testcase, app.StructParameterUI.StructNameDropDownUI.MainDropDown, "SpeedParams")
      press(testcase, app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton)

      for name = ["HorizontalPosition", "SpeedProfile", "ZeroSpeedThreshold", "MaxStep", "StopDuration", "ZoneStartTime"]
        verifyEqual(testcase, app.(name + "UI").ValueText, "SpeedParams." + name)
      end  % for
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyTimingCheckbox(testcase, app.StopDurationUI, false)
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)

      expected = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=params.HorizontalPosition, SpeedProfile=params.SpeedProfile, ...
        ZeroSpeedThreshold=params.ZeroSpeedThreshold, MaxStep=params.MaxStep, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=params.ZoneStartTime);
      verifyEqual(testcase, mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)
      verifyEqual(testcase, app.NumberOfZonesUI.MainDoubleValue, 3)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from SpeedParams."; "OK"])

    end  % function

    function uitest_getPartialStruct(testcase)
      %%
      % A struct with some of the fields loads only these fields, and lists the missing ones.
      evalin("base", "PartialParams = struct(MaxStep=1/8);")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      num_points = app.NumberOfTimePointsUI.MainDoubleValue;

      type(testcase, app.StructParameterUI.StructNameDropDownUI.MainDropDown, "PartialParams")
      press(testcase, app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton)

      verifyEqual(testcase, app.MaxStepUI.ValueText, "PartialParams.MaxStep")
      verifyEqual(testcase, app.HorizontalPositionUI.ValueText, "[0 1 3 4 5 7 8]")
      verifyEqual(testcase, app.StopDurationUI.ValueText, "0")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "StopDuration")
      verifyGreaterThan(testcase, app.NumberOfTimePointsUI.MainDoubleValue, num_points)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from PartialParams." + ...
        " Not found: HorizontalPosition, SpeedProfile, ZeroSpeedThreshold, StopDuration, ZoneStartTime, ZoneTiming"; "OK"])

    end  % function

    function uitest_getWithoutAutoUpdate(testcase)
      %%
      % "Get" updates the plot once even if auto update is off. The checkbox stays off.
      evalin("base", "PartialParams = struct(StopDuration=5);")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      press(testcase, app.UpdateButtonUI.CheckBoxUI.MainCheckBox)
      verifyFalse(testcase, logical(app.UpdateButtonUI.CheckBoxUI.Value))

      type(testcase, app.StructParameterUI.StructNameDropDownUI.MainDropDown, "PartialParams")
      press(testcase, app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton)

      stop_shade = findobj(app.TimeAxesUI.MainAxes, Tag="Stop");
      verifyNumElements(testcase, stop_shade, 1)
      verifyEqual(testcase, diff(stop_shade.Value), 5, AbsTol=1e-12)
      verifyFalse(testcase, logical(app.UpdateButtonUI.CheckBoxUI.Value))

    end  % function

    function test_getParametersObject(testcase)
      %%
      % An object of SpeedProfileAppParameters with its defaults gives the default result.
      evalin("base", "ObjectParams = mus2.sim.SpeedProfile.SpeedProfileAppParameters;")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      zone_data = app.ZoneData;

      loadParametersFromBaseWorkspace(app, StructName="ObjectParams")

      verifyEqual(testcase, app.MaxStepUI.ValueText, "ObjectParams.MaxStep")
      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from ObjectParams."; "OK"])

    end  % function

    function test_getNestedStruct(testcase)
      %%
      % A field path such as "Params.Speed" works, and the texts use the full path.
      evalin("base", "Params.Speed = struct(StopDuration=2);")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();

      loadParametersFromBaseWorkspace(app, StructName="Params.Speed")

      verifyEqual(testcase, app.StopDurationUI.ValueText, "Params.Speed.StopDuration")
      verifyEqual(testcase, app.ZoneData(2).Table1.TDerived(1) - app.ZoneData(1).Table1.TDerived(end), 2, AbsTol=1e-12)

    end  % function

    function test_getLenientNotFound(testcase)
      %%
      % A name that cannot be loaded changes nothing and is reported in the status area.
      % No exception and no plot update.
      evalin("base", "Params.Speed = struct(MaxStep=1/8);")
      evalin("base", "NotStruct = 1;")
      evalin("base", "EmptyStruct = struct();")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      zone_data = app.ZoneData;
      texts = string(arrayfun(@(ui) ui.ValueText, [app.HorizontalPositionUI, app.MaxStepUI, app.StopDurationUI], UniformOutput=false));

      cases = [ ...
        "Missing",           "Not found in the base workspace: Missing"
        "Params.Missing",    "Not found in the base workspace: Params.Missing"
        "NotStruct",         "Not a struct or an object: NotStruct"
        "EmptyStruct",       "No parameters found in EmptyStruct"
        "disp(1)",           "Invalid variable name: disp(1)"
        "Params.Speed; x=1", "Invalid variable name: Params.Speed; x=1"];
      for k = 1:height(cases)
        verifyWarningFree(testcase, @() loadParametersFromBaseWorkspace(app, StructName=cases(k, 1)))
        verifyEqual(testcase, app.StatusUI.ValueString, cases(k, 2))
      end  % for

      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, string(arrayfun(@(ui) ui.ValueText, [app.HorizontalPositionUI, app.MaxStepUI, app.StopDurationUI], UniformOutput=false)), texts)
      verifyFalse(testcase, evalin("base", "exist(""x"", ""var"")") == 1)

    end  % function

    function test_getLenientZoneTiming(testcase)
      %%
      % ZoneTiming matches permissively (case and partial match). An invalid value keeps the
      % current choice and is reported; the other fields are still loaded.
      evalin("base", "Partial = struct(ZoneTiming=""zone"");")
      evalin("base", "Invalid = struct(ZoneTiming=""xyz"", StopDuration=3);")
      evalin("base", "Ambiguous = struct(ZoneTiming=42, Extra=""ignored"");")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();

      loadParametersFromBaseWorkspace(app, StructName="Partial")
      drawnow  % The icons are redrawn at the next drawnow (after a callback in the app).
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyTimingCheckbox(testcase, app.ZoneStartTimeUI, true)
      verifyEqual(testcase, app.StatusUI.ValueString(end), "OK")

      loadParametersFromBaseWorkspace(app, StructName="Invalid")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyEqual(testcase, app.StopDurationUI.ValueText, "Invalid.StopDuration")
      verifyEqual(testcase, app.StatusUI.ValueString(2), "Invalid value: ZoneTiming")
      verifyEqual(testcase, app.StatusUI.ValueString(end), "OK")

      % Only an invalid ZoneTiming (and an unknown field): nothing is loaded.
      loadParametersFromBaseWorkspace(app, StructName="Ambiguous")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      verifyEqual(testcase, app.StatusUI.ValueString, ["No parameters found in Ambiguous"; "Invalid value: ZoneTiming"])

    end  % function

    function test_getLenientInvalidValue(testcase)
      %%
      % A field whose value is invalid shows its error icon, and the plot keeps the last result.
      evalin("base", "BadParams = struct(MaxStep=""abc"", StopDuration=2);")
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain();
      zone_data = app.ZoneData;

      verifyWarningFree(testcase, @() loadParametersFromBaseWorkspace(app, StructName="BadParams"))

      verifyTrue(testcase, app.MaxStepUI.hasError)
      verifyEqual(testcase, app.StopDurationUI.ValueText, "BadParams.StopDuration")
      verifyEqual(testcase, app.ZoneData, zone_data)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from BadParams. Not found: HorizontalPosition, SpeedProfile, ZeroSpeedThreshold, ZoneStartTime, ZoneTiming"; "Invalid value: Maximum step"])

    end  % function

    %% Launch with a parameter file and a struct

    function test_launchWithFileAndStruct(testcase)
      %%
      % The file is evaluated in the base workspace and the struct is loaded, as with "Get".
      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName=sampleParamsFile(), AppParameterStructName="SpeedParams"));
      params = evalin("base", "SpeedParams");

      verifyEqual(testcase, app.HorizontalPositionUI.ValueText, "SpeedParams.HorizontalPosition")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "ZoneStartTime")
      expected = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=params.HorizontalPosition, SpeedProfile=params.SpeedProfile, ...
        ZeroSpeedThreshold=params.ZeroSpeedThreshold, MaxStep=params.MaxStep, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=params.ZoneStartTime);
      verifyEqual(testcase, mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1), expected)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from SpeedParams."; "OK"])
      verifyEqual(testcase, app.AppParameterStructName, "SpeedParams")

      % The drop downs show the file and the name, and "Get" is ready.
      verifyTrue(testcase, endsWith(app.StructParameterUI.ParameterFileDropDownUI.Value, "SpeedProfile_SampleParams1.m"))
      verifyEqual(testcase, app.StructParameterUI.StructNameDropDownUI.Value, "SpeedParams")
      verifyEqual(testcase, string(app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "on")

    end  % function

    function test_launchFileIsEvaluatedOnce(testcase)
      %%
      % The file is evaluated once, and the working folder does not change.
      % A file name relative to the working folder also works.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      writelines(["if exist(""EvalCount"", ""var""), EvalCount = EvalCount + 1; else, EvalCount = 1; end"
        "CountParams = struct(MaxStep=1/8);"], fullfile(folder, "countParams.m"))
      applyFixture(testcase, matlab.unittest.fixtures.CurrentFolderFixture(folder));
      current_folder = pwd;

      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(AppParameterFileName="countParams.m", AppParameterStructName="CountParams");

      verifyEqual(testcase, evalin("base", "EvalCount"), 1)
      verifyEqual(testcase, app.MaxStepUI.ValueText, "CountParams.MaxStep")
      verifyEqual(testcase, app.StructParameterUI.ParameterFileFullPath, string(fullfile(folder, "countParams.m")))
      verifyEqual(testcase, pwd, current_folder)

    end  % function

    function test_launchFileOnPath(testcase)
      %%
      % A file name without a folder which is not in the current folder is found on the MATLAB
      % path, with or without the extension. A name with a folder is not searched on the path.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      applyFixture(testcase, matlab.unittest.fixtures.CurrentFolderFixture(folder));

      for file_name = ["SpeedProfile_SampleParams1.m", "SpeedProfile_SampleParams1"]
        app = mus2.sim.SpeedProfile.SpeedProfileAppMain(AppParameterFileName=file_name, AppParameterStructName="SpeedParams");
        verifyEqual(testcase, app.StructParameterUI.ParameterFileFullPath, sampleParamsFile())
        verifyEqual(testcase, app.MaxStepUI.ValueText, "SpeedParams.MaxStep")
        verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from SpeedParams."; "OK"])
        verifyEqual(testcase, string(pwd), folder)
      end  % for

      app = verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName=fullfile("sub", "SpeedProfile_SampleParams1.m"), AppParameterStructName="SpeedParams"), ...
        "SpeedProfileAppMain:InvalidAppParameterFileName");
      verifyEqual(testcase, app.MaxStepUI.ValueText, "1/4")

      % A name on the path which is not a script file (a built-in function) is not a parameter file.
      verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain(AppParameterFileName="sin"), ...
        "SpeedProfileAppMain:InvalidAppParameterFileName");

    end  % function

    function test_launchFileInCurrentFolderWins(testcase)
      %%
      % A file in the current folder wins over a file with the same name on the path, as in MATLAB.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      writelines("SpeedParams = struct(MaxStep=1/8);", fullfile(folder, "SpeedProfile_SampleParams1.m"))
      applyFixture(testcase, matlab.unittest.fixtures.CurrentFolderFixture(folder));

      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(AppParameterFileName="SpeedProfile_SampleParams1.m", AppParameterStructName="SpeedParams");

      verifyEqual(testcase, app.StructParameterUI.ParameterFileFullPath, fullfile(folder, "SpeedProfile_SampleParams1.m"))
      verifyClass(testcase, evalin("base", "SpeedParams"), "struct")
      verifyEqual(testcase, app.ZoneTimingUI.Value, "StopDuration")
      verifySubstring(testcase, statusText(app), "Not found: HorizontalPosition")

    end  % function

    function test_launchWithStructOnly(testcase)
      %%
      % A struct which already exists in the base workspace. It wins over the field texts.
      evalin("base", "LaunchParams = struct(MaxStep=1/8, StopDuration=2);")

      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        MaxStep="1/2", AppParameterStructName="LaunchParams"));

      verifyEqual(testcase, app.MaxStepUI.ValueText, "LaunchParams.MaxStep")
      verifyEqual(testcase, app.StopDurationUI.ValueText, "LaunchParams.StopDuration")
      verifyEqual(testcase, app.HorizontalPositionUI.ValueText, "[0 1 3 4 5 7 8]")
      verifyEqual(testcase, app.ZoneData(2).Table1.TDerived(1) - app.ZoneData(1).Table1.TDerived(end), 2, AbsTol=1e-12)
      verifyEqual(testcase, app.AppParameterStructName, "LaunchParams")

    end  % function

    function test_launchLenientFile(testcase)
      %%
      % A problem with the file gives a warning and a message in the status area.
      % The app opens with the field texts (the defaults here).
      app = verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName="no_such_file.m", AppParameterStructName="SpeedParams"), ...
        "SpeedProfileAppMain:InvalidAppParameterFileName");
      verifyTrue(testcase, isvalid(app.Window.MainFigure))
      verifyEqual(testcase, app.StatusUI.ValueString, ["Parameter file not found: no_such_file.m"; "OK"])
      verifyEqual(testcase, app.MaxStepUI.ValueText, "1/4")
      verifyEqual(testcase, app.AppParameterStructName, "")

      % Without a struct name, the file is evaluated and selected, but nothing is loaded.
      app = verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName=sampleParamsFile()), "SpeedProfileAppMain:AppParameterStructNameIsRequired");
      verifyEqual(testcase, evalin("base", "class(SpeedParams)"), 'mus2.sim.SpeedProfile.SpeedProfileAppParameters')
      verifyTrue(testcase, endsWith(app.StructParameterUI.ParameterFileDropDownUI.Value, "SpeedProfile_SampleParams1.m"))
      verifyEqual(testcase, app.MaxStepUI.ValueText, "1/4")
      verifySubstring(testcase, statusText(app), "Select a variable name and click Get.")

    end  % function

    function test_launchLenientFileThrows(testcase)
      %%
      % A file which throws: warning, nothing loaded, and the working folder does not change.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      file = fullfile(folder, "brokenParams.m");
      writelines("error(""test:broken"", ""The parameter file is broken."")", file)
      current_folder = pwd;

      app = verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName=file, AppParameterStructName="BrokenParams"), ...
        "SpeedProfileAppMain:AppParameterFileFailed");

      verifyEqual(testcase, pwd, current_folder)
      verifySubstring(testcase, statusText(app), "The parameter file is broken.")
      verifyEqual(testcase, app.StatusUI.ValueString(end), "OK")
      verifyEqual(testcase, app.MaxStepUI.ValueText, "1/4")

    end  % function

    function test_launchLenientStruct(testcase)
      %%
      % A struct name which cannot be loaded: the app opens with the field texts, and the status
      % area tells why (as with "Get"). A name which is not a variable name is not evaluated.
      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterStructName="NoSuchParams"));
      verifyEqual(testcase, app.StatusUI.ValueString, "Not found in the base workspace: NoSuchParams")
      verifyNumElements(testcase, app.ZoneData, 2)
      verifyEqual(testcase, app.AppParameterStructName, "")

      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterStructName="assignin('base', 'Injected', 1)"));
      verifyEqual(testcase, app.StatusUI.ValueString, "Invalid variable name: assignin('base', 'Injected', 1)")
      verifyFalse(testcase, evalin("base", "exist(""Injected"", ""var"")") == 1)
      verifyEqual(testcase, app.StructParameterUI.StructNameDropDownUI.Value, "")

    end  % function

    %% Write v(t) to a lookup table block ("Set")
    % The sample model is changed in memory only and never saved (bdclose all in the teardown).

    function test_blockSelectorLayout(testcase)
      %%
      % The block selector lists both lookup table blocks of the sample model, and shows only Set.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;

      app.SelectorUI.ModelFileFullPath = sampleModelFile();

      verifyEqual(testcase, sort(app.SelectorUI.BlockPathDropDownUI.Items), ...
        ["", "SpeedProfileApp_SampleModel / 1-D Lookup Table", "SpeedProfileApp_SampleModel / PS Lookup Table (1D)"]')
      verifyTrue(testcase, app.SelectorUI.SetOnly)
      verifyEqual(testcase, app.SelectorUI.BlockRow.ColumnWidth{4}, 0)

    end  % function

    function uitest_setToPSLookupTable(testcase)
      %%
      % Set writes x = t and f = v(t) with smooth interpolation and nearest extrapolation.
      % The units of the block are not changed.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      block = "SpeedProfileApp_SampleModel/PS Lookup Table (1D)";
      selectBlock(app, block)

      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)

      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);
      verifyEqual(testcase, numbersOf(get_param(block, "x")), timed_profile.TDerived', RelTol=1e-14)
      verifyEqual(testcase, numbersOf(get_param(block, "f")), timed_profile.VRefined', RelTol=1e-14, AbsTol=1e-14)
      verifyEqual(testcase, string(get_param(block, "interp_method")), "simscape.enum.interpolation.smooth")
      verifyEqual(testcase, string(get_param(block, "extrap_method")), "simscape.enum.extrapolation.nearest")
      verifyEqual(testcase, string(get_param(block, "x_unit")), "s")
      verifyEqual(testcase, string(get_param(block, "f_unit")), "km/hr")
      verifyEqual(testcase, app.StatusUI.ValueString, ["Set to the block: " + block; "OK"])

    end  % function

    function uitest_setToSimulinkLookupTable(testcase)
      %%
      % Set writes the breakpoints and the table with Akima spline interpolation and Clip
      % extrapolation (the equivalent of smooth and nearest).
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(StopDuration="2");
      block = "SpeedProfileApp_SampleModel/1-D Lookup Table";
      selectBlock(app, block)

      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)

      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);
      verifyEqual(testcase, numbersOf(get_param(block, "BreakpointsForDimension1")), timed_profile.TDerived', RelTol=1e-14)
      verifyEqual(testcase, numbersOf(get_param(block, "Table")), timed_profile.VRefined', RelTol=1e-14, AbsTol=1e-14)
      verifyEqual(testcase, string(get_param(block, "InterpMethod")), "Akima spline")
      verifyEqual(testcase, string(get_param(block, "ExtrapMethod")), "Clip")
      verifyEqual(testcase, app.StatusUI.ValueString, ["Set to the block: " + block; "OK"])

    end  % function

    function uitest_setRefusedOnInvalidFields(testcase)
      %%
      % With invalid parameters, Set does not change the block and says so.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      block = "SpeedProfileApp_SampleModel/PS Lookup Table (1D)";
      selectBlock(app, block)
      x_before = string(get_param(block, "x"));

      type(testcase, app.SpeedProfileUI.ValueTextUI.MainEditField, "[0 2 -1 0 3 3 0]")
      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)

      verifyEqual(testcase, string(get_param(block, "x")), x_before)
      verifyEqual(testcase, app.StatusUI.ValueString(1), "Not set to the block: " + block)
      verifyEqual(testcase, string(get_param("SpeedProfileApp_SampleModel", "Dirty")), "off")

    end  % function

    function uitest_setUpdatesFirst(testcase)
      %%
      % With auto update off, Set first updates, so that the block gets what the plots show.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain;
      block = "SpeedProfileApp_SampleModel/PS Lookup Table (1D)";
      selectBlock(app, block)
      press(testcase, app.UpdateButtonUI.CheckBoxUI.MainCheckBox)

      type(testcase, app.StopDurationUI.ValueTextUI.MainEditField, "3")
      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)

      t = numbersOf(get_param(block, "x"));
      verifyEqual(testcase, t(end), app.TotalTimeUI.MainDoubleValue, AbsTol=1e-4)
      verifyNumElements(testcase, findobj(app.TimeAxesUI.MainAxes, Tag="Stop"), 1)

    end  % function

    function test_setWithManyPoints(testcase)
      %%
      % Thousands of points: the times stay strictly ascending after the rounding to text.
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(MaxStep="1e-3", StopDuration="1e-9");
      block = "SpeedProfileApp_SampleModel/1-D Lookup Table";
      selectBlock(app, block)

      app.SelectorUI.SetParametersToBlockCallback()

      t = numbersOf(get_param(block, "BreakpointsForDimension1"));
      verifyGreaterThan(testcase, numel(t), 1000)
      verifyTrue(testcase, issorted(t, "strictascend"))
      verifyEqual(testcase, app.StatusUI.ValueString(1), "Set to the block: " + block)

    end  % function

    function uitest_launchWithBlockPath(testcase)
      %%
      % BlockPath selects the model (found on the path) and the block; Set writes to it.
      % Launching does not change the block.
      block = "SpeedProfileApp_SampleModel/1-D Lookup Table";
      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain(BlockPath=block));

      verifyEqual(testcase, app.SelectorUI.ModelFileFullPath, sampleModelFile())
      verifyEqual(testcase, app.SelectorUI.BlockPath, block)
      verifyEqual(testcase, app.StatusUI.ValueString, "OK")
      verifyEqual(testcase, string(get_param("SpeedProfileApp_SampleModel", "Dirty")), "off")

      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)

      timed_profile = mus2.sim.SpeedProfile.spliceZones(app.ZoneData.Table1);
      verifyEqual(testcase, numbersOf(get_param(block, "BreakpointsForDimension1")), timed_profile.TDerived', RelTol=1e-14)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Set to the block: " + block; "OK"])

    end  % function

    function test_launchLenientBlockPath(testcase)
      %%
      % A block path which cannot be selected: a warning and a message in the status area;
      % the app opens and no block is selected.
      cases = [ ...
        "NoSuchModel/PS Lookup Table (1D)", "SpeedProfileAppMain:ModelNotFound", "Model not found: NoSuchModel"; ...
        "sin/x", "SpeedProfileAppMain:ModelNotFound", "Model not found: sin"; ...
        "SpeedProfileApp_SampleModel", "SpeedProfileAppMain:InvalidBlockPath", "Invalid block path: SpeedProfileApp_SampleModel"; ...
        "SpeedProfileApp_SampleModel/Scope", "SpeedProfileAppMain:InvalidBlockPath", "Block not selected: SpeedProfileApp_SampleModel/Scope"];

      for k = 1:height(cases)
        app = verifyWarning(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain(BlockPath=cases(k, 1)), cases(k, 2));
        verifyTrue(testcase, isvalid(app.Window.MainFigure))
        verifyEqual(testcase, app.StatusUI.ValueString(1), cases(k, 3))
        verifyEqual(testcase, app.StatusUI.ValueString(end), "OK")
        verifyEqual(testcase, app.SelectorUI.BlockPath, "")
      end  % for

    end  % function

    function test_launchWithParametersAndBlockPath(testcase)
      %%
      % With a parameter file, the struct is loaded and the block is selected.
      block = "SpeedProfileApp_SampleModel/PS Lookup Table (1D)";
      app = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.SpeedProfileAppMain( ...
        AppParameterFileName=sampleParamsFile(), AppParameterStructName="SpeedParams", BlockPath=block));

      verifyEqual(testcase, app.MaxStepUI.ValueText, "SpeedParams.MaxStep")
      verifyEqual(testcase, app.SelectorUI.BlockPath, block)

    end  % function

  end  % methods
end  % classdef

% -----------------------------------------------------------------------------
% Local functions

function verifyTimingCheckbox(testcase, dvalue_ui, expected_checked)
% Verify Checked and the checkbox icon of a timing field (DoubleValueUI).
verifyEqual(testcase, dvalue_ui.Checked, expected_checked)
[~, name, ext] = fileparts(dvalue_ui.AlertUI.ImageSource);
if expected_checked
  verifyEqual(testcase, string(name) + ext, "mus-icon-checkbox-checked.svg")
else
  verifyEqual(testcase, string(name) + ext, "mus-icon-checkbox-unchecked.svg")
end  % if
end  % function

function file = sampleModelFile()
% Full path of the sample model with the two lookup table blocks.
file = string(mus2.FileUtil.getFileFullPath("SpeedProfileApp_SampleModel.mdl"));
end  % function

function selectBlock(app, block_path)
% Select the sample model and a block in the block selector, as the user does.
app.SelectorUI.ModelFileFullPath = sampleModelFile();
app.SelectorUI.BlockPath = block_path;
drawnow
end  % function

function numbers = numbersOf(text)
% Numbers of a vector text such as "[0 0.5 1]", without evaluating the text.
numbers = sscanf(erase(string(text), ["[" "]"]), "%f")';
end  % function

function file = sampleParamsFile()
% Full path of the sample parameter script.
file = string(mus2.FileUtil.getFileFullPath("SpeedProfile_SampleParams1.m"));
end  % function

function text = statusText(app)
% Text of the status area, one line per message line.
text = join(app.StatusUI.ValueString, newline);
end  % function
