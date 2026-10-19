classdef uiTest_DoubleValueUI < matlab.uitest.TestCase
  % Class-based unit test for app

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html

  % Copyright 2024-2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup_1(testcase)
      %%
      % Close all before test
      close all
      bdclose all

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAllAfterTest)
      function closeAllAfterTest
        % Close all figure windows. This closes not only the test targets but also other figure windows.
        figs = findall(0, Type="Figure");
        if not(any(isempty(figs)))
          disp("Deleting figures (" + numel(figs) + ")")
          delete(figs)
        end  % if
        bdclose all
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
      verifyWarningFree(testcase, @DemoApp_DoubleValueUI_1_simplest)
    end  % function

    function clean_launch_2(testcase)
      verifyWarningFree(testcase, @DemoApp_DoubleValueUI_2)
    end  % function

    %% Gesture test

    function Gesture_1(testcase)
      app = DemoApp_DoubleValueUI_1_simplest;
      dvalue_ui = app.DoubleValueUI_1;

      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "pi")
      verifyEqual(testcase, dvalue_ui.ValueText, "pi")
      verifyEqual(testcase, dvalue_ui.MainDoubleValue, pi)
      verifyEqual(testcase, dvalue_ui.InfoText, "3.1416")
      verifyFalse(testcase, dvalue_ui.hasError)

      % The Info UI is hidden because the value text is the same as the value except for the spacing.
      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "[0 2]")
      verifyEqual(testcase, dvalue_ui.ValueText, "[0 2]")
      verifyEqual(testcase, dvalue_ui.MainDoubleValue, [0 2])
      verifyEqual(testcase, dvalue_ui.InfoText, "")
      verifyFalse(testcase, dvalue_ui.hasError)

      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "ones(2)")
      verifyEqual(testcase, dvalue_ui.ValueText, "ones(2)")
      verifyEqual(testcase, dvalue_ui.MainDoubleValue, ones(2))
      verifyEqual(testcase, dvalue_ui.InfoText, "[1, 1; 1, 1]")
      verifyFalse(testcase, dvalue_ui.hasError)
    end  % function

    %% Base workspace

    function BaseWorkspace_1(testcase)

      evalin("base", "x = [-5, 3];")

      app = DemoApp_DoubleValueUI_1_simplest;
      type(testcase, app.DoubleValueUI_1.ValueTextUI.MainEditField, "2.*x")

      verifyEqual(testcase, app.DoubleValueUI_1.ValueText, "2.*x")
      verifyEqual(testcase, app.DoubleValueUI_1.MainDoubleValue, [-10, 6])

    end  % function

    function BaseWorkspace_2(testcase)

      evalin("base", "a = struct; a.b.c = [1 2; 3 4];")

      app = DemoApp_DoubleValueUI_2;
      type(testcase, app.DoubleValueUI_1.ValueTextUI.MainEditField, "2.*a.b.c")

      verifyEqual(testcase, app.DoubleValueUI_1.ValueText, "2.*a.b.c")
      verifyEqual(testcase, app.DoubleValueUI_1.MainDoubleValue, [2 4; 6 8])

    end  % function

    %% Alert icon

    function Alert_InitialState(testcase)
      % The error icon must be hidden before any value is entered.
      app = DemoApp_DoubleValueUI_1_simplest;
      dvalue_ui = app.DoubleValueUI_1;

      verifyEqual(testcase, dvalue_ui.AlertUI.MainImage.Visible, matlab.lang.OnOffSwitchState("off"))
      verifyFalse(testcase, dvalue_ui.hasError)
    end  % function

    function Alert_Recovery(testcase)
      % The error icon must appear for an invalid text and disappear for a valid text.
      app = DemoApp_DoubleValueUI_2;
      dvalue_ui = app.DoubleValueUI_1;

      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "0-")
      verifyEqual(testcase, dvalue_ui.AlertUI.MainImage.Visible, matlab.lang.OnOffSwitchState("on"))
      verifyTrue(testcase, dvalue_ui.hasError)
      verifyNotEqual(testcase, string(dvalue_ui.AlertUI.MainImage.Tooltip), "")
      verifyNotEmpty(testcase, dvalue_ui.AlertUI.ImageClickedCallback)

      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "1")
      verifyEqual(testcase, dvalue_ui.AlertUI.MainImage.Visible, matlab.lang.OnOffSwitchState("off"))
      verifyFalse(testcase, dvalue_ui.hasError)
      verifyEqual(testcase, string(dvalue_ui.AlertUI.MainImage.Tooltip), "")
      % Clicking the hidden icon must not copy the old message.
      verifyEmpty(testcase, dvalue_ui.AlertUI.ImageClickedCallback)
    end  % function

    %% MainDoubleValue

    function MainDoubleValue_NonScalar(testcase)
      app = DemoApp_DoubleValueUI_1_simplest;
      dvalue_ui = app.DoubleValueUI_1;

      dvalue_ui.MainDoubleValue = [1 2];

      verifyEqual(testcase, dvalue_ui.ValueText, "[1, 2]")
      verifyEqual(testcase, dvalue_ui.MainDoubleValue, [1 2])
      verifyFalse(testcase, dvalue_ui.hasError)
    end  % function

    %% Callback and event

    function ValueChanged_1(testcase)
      % The callback and the event must run once per user edit,
      % and must not run when ValueText is set from code.
      app = DemoApp_DoubleValueUI_1_simplest;
      dvalue_ui = app.DoubleValueUI_1;

      callback_count = 0;
      event_count = 0;
      dvalue_ui.ValueChangedCallback = @countCallback;
      listener = addlistener(dvalue_ui, "DoubleValueChanged", @(~, ~) countEvent);
      addTeardown(testcase, @() delete(listener))

      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "3")
      verifyEqual(testcase, callback_count, 1)
      verifyEqual(testcase, event_count, 1)

      dvalue_ui.ValueText = "4";
      drawnow
      verifyEqual(testcase, callback_count, 1)
      verifyEqual(testcase, event_count, 1)

      % An invalid text calls neither the callback nor the event.
      type(testcase, dvalue_ui.ValueTextUI.MainEditField, "0-")
      verifyEqual(testcase, callback_count, 1)
      verifyEqual(testcase, event_count, 1)

      function countCallback
        callback_count = callback_count + 1;
      end  % nested function
      function countEvent
        event_count = event_count + 1;
      end  % nested function
    end  % function

    %% Read-only value text

    function ReadOnlyValueText_1(testcase)
      % ReadOnlyValueText is applied at the first update.
      main_figure = uifigure;
      grid = uigridlayout(main_figure, [1 1]);
      dvalue_ui = mus1.AppUtil.Component.DoubleValueUI(grid, ReadOnlyValueText=true);
      drawnow

      verifyFalse(testcase, logical(dvalue_ui.ValueTextUI.MainEditField.Editable))
    end  % function

    %% Info UI

    function InfoUI_1(testcase)
      % The Info UI is hidden when the value text is the same as the value,
      % and shown with the evaluated value otherwise.
      app = DemoApp_DoubleValueUI_2;

      % "1.2"
      dvalue_ui = app.DoubleValueUI_1;
      verifyEqual(testcase, dvalue_ui.InfoText, "")
      verifyEqual(testcase, dvalue_ui.info_layout.ColumnWidth{1}, 0)

      % "[0, 2*pi]"
      dvalue_ui = app.DoubleValueUI_2;
      verifyEqual(testcase, dvalue_ui.InfoText, "[0, 6.2832]")
      verifyEqual(testcase, dvalue_ui.info_layout.ColumnWidth{1}, dvalue_ui.InfoUIWidth)
    end  % function

    %% Outside of a figure

    function NoFigure_1(testcase)
      % Without a figure, an invalid value text throws an error instead of showing the error icon.
      main_figure = uifigure(Visible="off");
      grid = uigridlayout(main_figure, [1 1]);
      dvalue_ui = mus1.AppUtil.Component.DoubleValueUI(grid);
      dvalue_ui.Parent = [];
      addTeardown(testcase, @() delete(dvalue_ui))

      verifyError(testcase, @() set(dvalue_ui, "ValueText", "0-"), ...
        "DoubleValueUI:DoubleValue:processValueText:InvalidValueText")

      % A valid value text works without a figure.
      dvalue_ui.MainDoubleValue = [3 4];
      verifyEqual(testcase, dvalue_ui.ValueText, "[3, 4]")
    end  % function

  end  % methods
end  % classdef
