classdef SpeedProfileAppMain < handle
  % Convert a speed profile over position, v(x), to a profile over time, v(t), and plot both.
  %
  %   App = mus1.sim.SpeedProfile.SpeedProfileAppMain(HorizontalPosition="[0 1 3 4 5 7 8]", ...)
  %   opens the app. The name-value arguments are the texts of the parameter fields. The
  %   computation is that of mus1.sim.SpeedProfile.getTimedProfile.
  %
  %   See also mus1.sim.SpeedProfile.getTimedProfile, mus1.sim.SpeedProfile.plotTimedProfile

  % Copyright 2026 The MathWorks, Inc.

  properties
    % Result of the last update (the output of buildZoneData).
    ZoneData (1,:) struct

    % -------------------------------------------------------------------------
    % GUI parts

    Window mus1.AppUtil.AppWindow

    HorizontalPositionUI mus1.AppUtil.Component.DoubleValueUI
    SpeedProfileUI mus1.AppUtil.Component.DoubleValueUI
    ZeroSpeedThresholdUI mus1.AppUtil.Component.DoubleValueUI
    MaxStepUI mus1.AppUtil.Component.DoubleValueUI

    ZoneTimingUI mus1.AppUtil.Component.DropDown
    StopDurationUI mus1.AppUtil.Component.DoubleValueUI
    ZoneStartTimeUI mus1.AppUtil.Component.DoubleValueUI

    UpdateButtonUI mus1.AppUtil.Component.EnabledButton
    OpenInFigureWindowUI mus1.AppUtil.Component.Hyperlink
    PositionAxesUI mus1.AppUtil.Graphics.Axes
    TimeAxesUI mus1.AppUtil.Graphics.Axes
  end  % properties

  properties (Constant, Access=private)
    width_unit = mus1.AppUtil.Constant.Width{"unitwidth"}
    name_ui_width = mus1.AppUtil.Constant.Width{"unitwidth"} * 22
    button_width = mus1.AppUtil.Constant.Width{"unitwidth"} * 12

    % Width of the alert icon of DoubleValueUI, so that the drop down aligns with the edit fields.
    alert_ui_width = 30

    axes_height = 250
  end  % properties

  methods

    function App = SpeedProfileAppMain(NameValuePair)
      %%
      arguments (Input)
        NameValuePair.HorizontalPosition (1,1) string = "[0 1 3 4 5 7 8]"
        NameValuePair.SpeedProfile (1,1) string = "[0 2 2 0 3 3 0]"
        NameValuePair.ZeroSpeedThreshold (1,1) string = "1e-6"
        NameValuePair.MaxStep (1,1) string = "1/4"

        NameValuePair.ZoneTiming (1,1) string {mustBeMember(NameValuePair.ZoneTiming, ["StopDuration" "ZoneStartTime"])} = "StopDuration"
        NameValuePair.StopDuration (1,1) string = "0"
        NameValuePair.ZoneStartTime (1,1) string = "[0 5]"
      end  % arguments

      % Do not declare the output arguments for a class constructor.

      % -----------------------------------------------------------------------
      % Before building app GUI

      main_figure = uifigure(Visible="off");

      meta_data = metaclass(App);

      App.Window = mus1.AppUtil.AppWindow(main_figure, SourceFile=which(meta_data.Name));
      App.Window.Name = mus1.CodeUtil.i18n("Speed Profile App");
      App.Window.Height = 600;
      App.Window.Width = 1000;

      % -----------------------------------------------------------------------
      build_app_gui(App)
      % -----------------------------------------------------------------------
      % After building app GUI

      App.HorizontalPositionUI.ValueText = NameValuePair.HorizontalPosition;
      App.SpeedProfileUI.ValueText = NameValuePair.SpeedProfile;
      App.ZeroSpeedThresholdUI.ValueText = NameValuePair.ZeroSpeedThreshold;
      App.MaxStepUI.ValueText = NameValuePair.MaxStep;

      App.ZoneTimingUI.Value = NameValuePair.ZoneTiming;
      App.StopDurationUI.ValueText = NameValuePair.StopDuration;
      App.ZoneStartTimeUI.ValueText = NameValuePair.ZoneStartTime;

      % -----------------------------------------------------------------------
      App.UpdateButtonUI.ButtonDisable = "on";
      auto_update_plot(App)

      movegui(main_figure, "center")
      main_figure.Visible = "on";
      drawnow
      if nargout == 0
        clear App
      end  % if
    end  % function

    function build_app_gui(App)
      %%
      main_vertical_container = App.Window.MainVerticalContainer;
      main_column_grid = addVerticalGridLayout(main_vertical_container);
      main_horizontal_container = mus1.AppUtil.HorizontalContainer(main_column_grid);

      % =======================================================================
      % Left area
      % =======================================================================
      left_row_grid = addHorizontalGridLayout(main_horizontal_container);
      left_vertical_container = mus1.AppUtil.VerticalContainer(left_row_grid);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      label_ui = mus1.AppUtil.Component.Label(left_column_grid);
      label_ui.Text = mus1.CodeUtil.i18n("\textbf{Parameters}");

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.HorizontalPositionUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.HorizontalPositionUI.NameText = mus1.CodeUtil.i18n("Horizontal position, $x$");
      App.HorizontalPositionUI.NameUIWidth = App.name_ui_width;
      App.HorizontalPositionUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.SpeedProfileUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.SpeedProfileUI.NameText = mus1.CodeUtil.i18n("Speed, $v$");
      App.SpeedProfileUI.NameUIWidth = App.name_ui_width;
      App.SpeedProfileUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZeroSpeedThresholdUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZeroSpeedThresholdUI.NameText = mus1.CodeUtil.i18n("Zero speed threshold");
      App.ZeroSpeedThresholdUI.NameUIWidth = App.name_ui_width;
      App.ZeroSpeedThresholdUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.MaxStepUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.MaxStepUI.NameText = mus1.CodeUtil.i18n("Maximum step");
      App.MaxStepUI.NameUIWidth = App.name_ui_width;
      App.MaxStepUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);
      horizontal_container = mus1.AppUtil.HorizontalContainer(left_column_grid);

      row_grid = addHorizontalGridLayout(horizontal_container, Width="fit");
      label_ui = mus1.AppUtil.Component.Label(row_grid);
      % Add the width of the alert icon of DoubleValueUI, so that the drop down is aligned with
      % the edit fields below it.
      label_ui.ComponentWidth = App.name_ui_width + App.alert_ui_width;
      label_ui.Text = mus1.CodeUtil.i18n("Zone timing");

      row_grid = addHorizontalGridLayout(horizontal_container);
      App.ZoneTimingUI = mus1.AppUtil.Component.DropDown(row_grid);
      App.ZoneTimingUI.Items = [mus1.CodeUtil.i18n("Stop duration"), mus1.CodeUtil.i18n("Zone start time")];
      App.ZoneTimingUI.MainDropDown.ItemsData = ["StopDuration", "ZoneStartTime"];
      App.ZoneTimingUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.StopDurationUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.StopDurationUI.NameText = mus1.CodeUtil.i18n("Stop duration");
      App.StopDurationUI.NameUIWidth = App.name_ui_width;
      App.StopDurationUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZoneStartTimeUI = mus1.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZoneStartTimeUI.NameText = mus1.CodeUtil.i18n("Zone start time");
      App.ZoneStartTimeUI.NameUIWidth = App.name_ui_width;
      App.ZoneStartTimeUI.ValueChangedCallback = @() auto_update_plot(App);

      % =======================================================================
      % Right area
      % =======================================================================
      right_row_grid = addHorizontalGridLayout(main_horizontal_container);
      right_vertical_container = mus1.AppUtil.VerticalContainer(right_row_grid);

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);
      horizontal_container = mus1.AppUtil.HorizontalContainer(right_column_grid);

      row_grid = addHorizontalGridLayout(horizontal_container, Width="fit");
      App.UpdateButtonUI = mus1.AppUtil.Component.EnabledButton(row_grid);
      App.UpdateButtonUI.HorizontalAlignment = "left";
      App.UpdateButtonUI.ButtonUIWidth = App.button_width + App.width_unit;
      App.UpdateButtonUI.ButtonWidth = App.button_width;
      App.UpdateButtonUI.CheckBoxUIWidth = "fit";
      App.UpdateButtonUI.CheckBoxWidth = "fit";
      App.UpdateButtonUI.ButtonText = "Update";
      App.UpdateButtonUI.ButtonUI.MainButton.Icon = fullfile(matlabroot, "toolbox", "matlab", "icons", "tool_rotate_3d.png");
      App.UpdateButtonUI.CheckBoxText = mus1.CodeUtil.i18n("Auto update");
      App.UpdateButtonUI.ButtonPushedCallback = @() update_plot(App);
      % Set false to auto-update and keep it until the entire app is ready.
      App.UpdateButtonUI.ButtonEnable = "on";

      row_grid = addHorizontalGridLayout(horizontal_container);
      App.OpenInFigureWindowUI = mus1.AppUtil.Component.Hyperlink(row_grid);
      App.OpenInFigureWindowUI.Text = mus1.CodeUtil.i18n("Open in figure window");
      App.OpenInFigureWindowUI.HorizontalAlignment = "right";
      App.OpenInFigureWindowUI.HyperlinkClickedCallback = @() update_plot(App, StandAloneFigure=true);

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);

      App.PositionAxesUI = mus1.AppUtil.Graphics.Axes(right_column_grid);
      App.PositionAxesUI.ComponentHeight = App.axes_height;

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);

      App.TimeAxesUI = mus1.AppUtil.Graphics.Axes(right_column_grid);
      App.TimeAxesUI.ComponentHeight = App.axes_height;

    end  % function

    function auto_update_plot(App)
      %%
      if App.UpdateButtonUI.CheckBoxUI.Value

        update_plot(App)

      end  % if
    end  % function

    function update_plot(App, NameValuePair)
      %%
      arguments (Input)
        App
        NameValuePair.StandAloneFigure (1,1) logical = false
      end  % arguments

      App.ZoneData = compute_zone_data(App);

      if NameValuePair.StandAloneFigure
        mus1.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData);
      else
        mus1.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData, ...
          Plot="Position", ParentAxes=App.PositionAxesUI.MainAxes);
        mus1.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData, ...
          Plot="Time", ParentAxes=App.TimeAxesUI.MainAxes);
      end  % if

    end  % function

    function zone_data = compute_zone_data(App)
      %%
      % Compute the zones from the values of the parameter fields, as getTimedProfile does.
      % Only the timing option of the selected zone timing is passed, because buildZoneData
      % errors if the option of the other mode is specified.

      arguments (Input)
        App
      end  % arguments

      arguments (Output)
        zone_data (1,:) struct
      end  % arguments

      zone_timing = App.ZoneTimingUI.Value;

      options = struct( ...
        HorizontalPosition = App.HorizontalPositionUI.MainDoubleValue, ...
        SpeedProfile = App.SpeedProfileUI.MainDoubleValue, ...
        ZeroSpeedThreshold = App.ZeroSpeedThresholdUI.MainDoubleValue, ...
        MaxStep = App.MaxStepUI.MainDoubleValue, ...
        ZoneTiming = zone_timing );
      if zone_timing == "StopDuration"
        options.StopDuration = App.StopDurationUI.MainDoubleValue;
      else
        options.ZoneStartTime = App.ZoneStartTimeUI.MainDoubleValue;
      end  % if

      name_value_cell = namedargs2cell(options);
      zone_data = mus1.sim.SpeedProfile.buildZoneData(name_value_cell{:});

    end  % function

  end  % methods
end  % classdef
