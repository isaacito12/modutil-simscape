classdef SpeedProfileAppMain < handle
  % Convert a speed profile over position, v(x), to a profile over time, v(t), and plot both.
  %
  %   App = mus2.sim.SpeedProfile.SpeedProfileAppMain(HorizontalPosition="[0 1 3 4 5 7 8]", ...)
  %   opens the app. The name-value arguments are the texts of the parameter fields. The
  %   computation is that of mus2.sim.SpeedProfile.getTimedProfile.
  %
  %   App = mus2.sim.SpeedProfile.SpeedProfileAppMain(AppParameterFileName=file, AppParameterStructName="SpeedParams")
  %   evaluates the parameter file in the base workspace and loads the struct, as the "Get"
  %   button. The app always opens: a problem gives a warning and a message in the status area.
  %
  %   App = mus2.sim.SpeedProfile.SpeedProfileAppMain(BlockPath="myModel/PS Lookup Table (1D)")
  %   selects the model (on the MATLAB path) and the lookup table block for the "Set" button,
  %   which writes t and v(t) to the block. Leniently as above.
  %
  %   See also mus2.sim.SpeedProfile.getTimedProfile, mus2.sim.SpeedProfile.plotTimedProfile

  % Copyright 2026 The MathWorks, Inc.

  properties
    % Result of the last update (the output of buildZoneData).
    ZoneData (1,:) struct

    % Name of the struct (or object) in the base workspace of the last successful "Get".
    AppParameterStructName (1,1) string = ""

    % -------------------------------------------------------------------------
    % GUI parts

    Window mus2.AppUtil.AppWindow

    HorizontalPositionUI mus2.AppUtil.Component.DoubleValueUI
    SpeedProfileUI mus2.AppUtil.Component.DoubleValueUI
    ZeroSpeedThresholdUI mus2.AppUtil.Component.DoubleValueUI
    MaxStepUI mus2.AppUtil.Component.DoubleValueUI

    ZoneTimingUI mus2.AppUtil.Component.DropDown
    StopDurationUI mus2.AppUtil.Component.DoubleValueUI
    ZoneStartTimeUI mus2.AppUtil.Component.DoubleValueUI

    NumberOfZonesUI mus2.AppUtil.Component.DoubleValueUI
    ZoneStartTimesUI mus2.AppUtil.Component.DoubleValueUI
    ZoneEndTimesUI mus2.AppUtil.Component.DoubleValueUI
    TotalTimeUI mus2.AppUtil.Component.DoubleValueUI
    NumberOfTimePointsUI mus2.AppUtil.Component.DoubleValueUI
    MaxSpeedUI mus2.AppUtil.Component.DoubleValueUI
    AverageSpeedUI mus2.AppUtil.Component.DoubleValueUI
    StatusUI mus2.AppUtil.Component.TextArea

    UpdateButtonUI mus2.AppUtil.Component.EnabledButton
    OpenInFigureWindowUI mus2.AppUtil.Component.Hyperlink
    PositionAxesUI mus2.AppUtil.Graphics.Axes
    TimeAxesUI mus2.AppUtil.Graphics.Axes

    StructParameterUI mus2.AppUtil.Component.BaseWorkspaceStructParameterUI
    SelectorUI mus2.AppUtil.Component.BlockSelectorUI
  end  % properties

  properties (Access=private)
    % Result of the last update_plot: true if it updated, false if the parameters were invalid.
    last_update_ok (1,1) logical = false
  end  % properties

  properties (Constant, Access=private)
    errorID (1,1) string = "SpeedProfileAppMain:"

    width_unit = mus2.AppUtil.Constant.Width{"unitwidth"}
    name_ui_width = mus2.AppUtil.Constant.Width{"unitwidth"} * 22
    button_width = mus2.AppUtil.Constant.Width{"unitwidth"} * 12

    % Width of the alert icon of DoubleValueUI, so that the drop down aligns with the edit fields.
    alert_ui_width = 30

    axes_height = 250

    % Number of decimals of the derived times.
    display_decimals = 4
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

        % Parameter file (evaluated in the base workspace) and struct (or object) to load.
        NameValuePair.AppParameterFileName (1,1) string = ""
        NameValuePair.AppParameterStructName (1,1) string = ""

        % Lookup table block to select in the block selector, e.g. "myModel/PS Lookup Table (1D)".
        NameValuePair.BlockPath (1,1) string = ""
      end  % arguments

      % Do not declare the output arguments for a class constructor.

      % -----------------------------------------------------------------------
      % Before building app GUI

      main_figure = uifigure(Visible="off");

      meta_data = metaclass(App);

      App.Window = mus2.AppUtil.AppWindow(main_figure, SourceFile=which(meta_data.Name));
      App.Window.Name = mus2.CodeUtil.i18n("Speed Profile App");
      App.Window.Height = 680;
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
      update_timing_fields(App)
      App.UpdateButtonUI.ButtonDisable = "on";
      auto_update_plot(App)

      % The struct is loaded last, so it wins over the field-text arguments above.
      load_app_parameters(App, NameValuePair.AppParameterFileName, NameValuePair.AppParameterStructName)
      select_launch_block(App, NameValuePair.BlockPath)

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
      main_horizontal_container = mus2.AppUtil.HorizontalContainer(main_column_grid);

      % =======================================================================
      % Left area
      % =======================================================================
      left_row_grid = addHorizontalGridLayout(main_horizontal_container);
      left_vertical_container = mus2.AppUtil.VerticalContainer(left_row_grid);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      % Use getFileFullPath to check that the file exists.
      % If it doesn't, an error is issued and the app doesn't start.
      html_file = mus2.CodeUtil.i18n("SpeedProfileApp_Description_mus2.html");
      mus2.FileUtil.getFileFullPath(html_file);

      link_ui = mus2.AppUtil.Component.Hyperlink(left_column_grid);
      link_ui.Text = mus2.CodeUtil.i18n("Description");
      link_ui.HyperlinkClickedCallback = @() web(html_file);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      label_ui = mus2.AppUtil.Component.Label(left_column_grid);
      label_ui.Text = mus2.CodeUtil.i18n("\textbf{Parameters}");

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.HorizontalPositionUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.HorizontalPositionUI.NameText = mus2.CodeUtil.i18n("Horizontal position, $x$");
      App.HorizontalPositionUI.NameUIWidth = App.name_ui_width;
      App.HorizontalPositionUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.SpeedProfileUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.SpeedProfileUI.NameText = mus2.CodeUtil.i18n("Speed, $v$");
      App.SpeedProfileUI.NameUIWidth = App.name_ui_width;
      App.SpeedProfileUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZeroSpeedThresholdUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZeroSpeedThresholdUI.NameText = mus2.CodeUtil.i18n("Zero speed threshold");
      App.ZeroSpeedThresholdUI.NameUIWidth = App.name_ui_width;
      App.ZeroSpeedThresholdUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.MaxStepUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.MaxStepUI.NameText = mus2.CodeUtil.i18n("Maximum step");
      App.MaxStepUI.NameUIWidth = App.name_ui_width;
      App.MaxStepUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);
      horizontal_container = mus2.AppUtil.HorizontalContainer(left_column_grid);

      row_grid = addHorizontalGridLayout(horizontal_container, Width="fit");
      label_ui = mus2.AppUtil.Component.Label(row_grid);
      % Add the width of the alert icon of DoubleValueUI, so that the drop down is aligned with
      % the edit fields below it.
      label_ui.ComponentWidth = App.name_ui_width + App.alert_ui_width;
      label_ui.Text = mus2.CodeUtil.i18n("Zone timing");

      row_grid = addHorizontalGridLayout(horizontal_container);
      App.ZoneTimingUI = mus2.AppUtil.Component.DropDown(row_grid);
      App.ZoneTimingUI.Items = [mus2.CodeUtil.i18n("Stop duration"), mus2.CodeUtil.i18n("Zone start time")];
      App.ZoneTimingUI.MainDropDown.ItemsData = ["StopDuration", "ZoneStartTime"];
      App.ZoneTimingUI.ValueChangedCallback = @() zone_timing_changed(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.StopDurationUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.StopDurationUI.NameText = mus2.CodeUtil.i18n("Stop duration");
      App.StopDurationUI.NameUIWidth = App.name_ui_width;
      % The checkbox icon shows whether the zone timing uses this field. Clicking it selects
      % this zone timing (on an invalid value, the icon shows the error instead).
      App.StopDurationUI.AlertIconMode = "checkbox";
      App.StopDurationUI.CheckboxTooltip = mus2.CodeUtil.i18n("Select");
      App.StopDurationUI.CheckboxClickedCallback = @() select_zone_timing(App, "StopDuration");
      App.StopDurationUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZoneStartTimeUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZoneStartTimeUI.NameText = mus2.CodeUtil.i18n("Zone start time");
      App.ZoneStartTimeUI.NameUIWidth = App.name_ui_width;
      App.ZoneStartTimeUI.AlertIconMode = "checkbox";
      App.ZoneStartTimeUI.CheckboxTooltip = mus2.CodeUtil.i18n("Select");
      App.ZoneStartTimeUI.CheckboxClickedCallback = @() select_zone_timing(App, "ZoneStartTime");
      App.ZoneStartTimeUI.ValueChangedCallback = @() auto_update_plot(App);

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      label_ui = mus2.AppUtil.Component.Label(left_column_grid);
      label_ui.Text = mus2.CodeUtil.i18n("\textbf{Derived parameters}");

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.NumberOfZonesUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.NumberOfZonesUI.NameText = mus2.CodeUtil.i18n("Number of zones");
      App.NumberOfZonesUI.NameUIWidth = App.name_ui_width;
      App.NumberOfZonesUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZoneStartTimesUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZoneStartTimesUI.NameText = mus2.CodeUtil.i18n("Zone start times");
      App.ZoneStartTimesUI.NameUIWidth = App.name_ui_width;
      App.ZoneStartTimesUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.ZoneEndTimesUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.ZoneEndTimesUI.NameText = mus2.CodeUtil.i18n("Zone end times");
      App.ZoneEndTimesUI.NameUIWidth = App.name_ui_width;
      App.ZoneEndTimesUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.TotalTimeUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.TotalTimeUI.NameText = mus2.CodeUtil.i18n("Total time");
      App.TotalTimeUI.NameUIWidth = App.name_ui_width;
      App.TotalTimeUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.NumberOfTimePointsUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.NumberOfTimePointsUI.NameText = mus2.CodeUtil.i18n("Number of time points");
      App.NumberOfTimePointsUI.NameUIWidth = App.name_ui_width;
      App.NumberOfTimePointsUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.MaxSpeedUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.MaxSpeedUI.NameText = mus2.CodeUtil.i18n("Maximum speed");
      App.MaxSpeedUI.NameUIWidth = App.name_ui_width;
      App.MaxSpeedUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      App.AverageSpeedUI = mus2.AppUtil.Component.DoubleValueUI(left_column_grid);
      App.AverageSpeedUI.NameText = mus2.CodeUtil.i18n("Average speed");
      App.AverageSpeedUI.NameUIWidth = App.name_ui_width;
      App.AverageSpeedUI.ReadOnlyValueText = true;

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      label_ui = mus2.AppUtil.Component.Label(left_column_grid);
      label_ui.Text = mus2.CodeUtil.i18n("\textbf{Status}");

      % -----------------------------------------------------------------------
      left_column_grid = addVerticalGridLayout(left_vertical_container);

      % Read-only text area: the user can select and copy the message, and a long message
      % scrolls. Messages are shown as they are (no interpreter).
      App.StatusUI = mus2.AppUtil.Component.TextArea(left_column_grid);
      App.StatusUI.MainTextArea.Editable = "off";
      App.StatusUI.MainTextArea.Placeholder = "";
      % TextArea requires an integer height (the one-line height is 20.9).
      App.StatusUI.ComponentHeight = round(3 * mus2.AppUtil.Constant.Height{"oneline"});
      App.StatusUI.ValueString = "";

      % =======================================================================
      % Right area
      % =======================================================================
      right_row_grid = addHorizontalGridLayout(main_horizontal_container);
      right_vertical_container = mus2.AppUtil.VerticalContainer(right_row_grid);

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);
      horizontal_container = mus2.AppUtil.HorizontalContainer(right_column_grid);

      row_grid = addHorizontalGridLayout(horizontal_container, Width="fit");
      App.UpdateButtonUI = mus2.AppUtil.Component.EnabledButton(row_grid);
      App.UpdateButtonUI.HorizontalAlignment = "left";
      App.UpdateButtonUI.ButtonUIWidth = App.button_width + App.width_unit;
      App.UpdateButtonUI.ButtonWidth = App.button_width;
      App.UpdateButtonUI.CheckBoxUIWidth = "fit";
      App.UpdateButtonUI.CheckBoxWidth = "fit";
      App.UpdateButtonUI.ButtonText = "Update";
      App.UpdateButtonUI.ButtonUI.MainButton.Icon = fullfile(matlabroot, "toolbox", "matlab", "icons", "tool_rotate_3d.png");
      App.UpdateButtonUI.CheckBoxText = mus2.CodeUtil.i18n("Auto update");
      App.UpdateButtonUI.ButtonPushedCallback = @() update_plot(App);
      % Set false to auto-update and keep it until the entire app is ready.
      App.UpdateButtonUI.ButtonEnable = "on";

      row_grid = addHorizontalGridLayout(horizontal_container);
      App.OpenInFigureWindowUI = mus2.AppUtil.Component.Hyperlink(row_grid);
      App.OpenInFigureWindowUI.Text = mus2.CodeUtil.i18n("Open in figure window");
      App.OpenInFigureWindowUI.HorizontalAlignment = "right";
      App.OpenInFigureWindowUI.HyperlinkClickedCallback = @() update_plot(App, StandAloneFigure=true);

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);

      App.PositionAxesUI = mus2.AppUtil.Graphics.Axes(right_column_grid);
      App.PositionAxesUI.ComponentHeight = App.axes_height;

      % -----------------------------------------------------------------------
      right_column_grid = addVerticalGridLayout(right_vertical_container);

      App.TimeAxesUI = mus2.AppUtil.Graphics.Axes(right_column_grid);
      App.TimeAxesUI.ComponentHeight = App.axes_height;

      % =======================================================================
      % Bottom area
      % =======================================================================
      main_column_grid = addVerticalGridLayout(main_vertical_container);
      mus2.AppUtil.Component.HorizontalLine(main_column_grid);

      % -----------------------------------------------------------------------
      main_column_grid = addVerticalGridLayout(main_vertical_container);
      App.StructParameterUI = mus2.AppUtil.Component.BaseWorkspaceStructParameterUI(main_column_grid);
      App.StructParameterUI.GetParametersFromBaseWorkspaceCallback = @() loadParametersFromBaseWorkspace(App);

      % -----------------------------------------------------------------------
      main_column_grid = addVerticalGridLayout(main_vertical_container);
      mus2.AppUtil.Component.HorizontalLine(main_column_grid);

      % -----------------------------------------------------------------------
      % Write v(t) to a Simscape PS Lookup Table (1D) block or a Simulink 1-D Lookup Table block,
      % as the Trace Generator App. Only "Set": v(x) cannot be derived back from a block.
      main_column_grid = addVerticalGridLayout(main_vertical_container);
      App.SelectorUI = mus2.AppUtil.Component.BlockSelectorUI(main_column_grid);
      App.SelectorUI.TargetSimscapeBlockNames = "PS Lookup Table (1D)";
      App.SelectorUI.FindBlockCallback = @mus2.ModelUtil.findLookupTable1DBlocks;
      App.SelectorUI.SetOnly = true;
      App.SelectorUI.SetParametersToBlockCallback = @() set_block_parameters(App);

    end  % function

    function loadParametersFromBaseWorkspace(App, NameValuePair)
      %%
      % Load the parameters from a struct or an object in the base workspace ("Get" button).
      % Each field refers to the base workspace, e.g. the text of MaxStepUI becomes
      % "SpeedParams.MaxStep". See SpeedProfileAppParameters for the field names.
      %
      % Lenient: this never throws. Missing fields are skipped, unknown fields are ignored, and
      % the result is reported in the status area. The plot is updated once, even if auto
      % update is off, because "Get" is an explicit command like the Update button.
      arguments (Input)
        App
        NameValuePair.StructName (1,1) string = ""
      end  % arguments

      if NameValuePair.StructName ~= ""
        struct_name = NameValuePair.StructName;
      else
        struct_name = string(App.StructParameterUI.StructNameDropDownUI.Value);
      end  % if
      struct_name = strip(struct_name);

      if struct_name == ""

        return

      end  % if

      % Only a variable name or a field path such as "Params.Speed", so that no other code
      % is evaluated in the base workspace.
      if not(mus2.CodeUtil.isVariableNameOrFieldPath(struct_name))
        App.StatusUI.ValueString = mus2.CodeUtil.i18n("Invalid variable name:") + " " + struct_name;

        return

      end  % if

      try
        params = evalin("base", struct_name + ";");
      catch
        App.StatusUI.ValueString = mus2.CodeUtil.i18n("Not found in the base workspace:") + " " + struct_name;

        return

      end  % try, catch

      if not(isscalar(params) && (isstruct(params) || isobject(params)))
        App.StatusUI.ValueString = mus2.CodeUtil.i18n("Not a struct or an object:") + " " + struct_name;

        return

      end  % if

      % Fields of DoubleValueUI. ZoneTiming (drop down) is loaded separately.
      value_field_names = ["HorizontalPosition", "SpeedProfile", "ZeroSpeedThreshold", "MaxStep", ...
        "StopDuration", "ZoneStartTime"];
      loaded_names = strings(1, 0);
      missing_names = strings(1, 0);
      invalid_lines = strings(0, 1);

      for name = value_field_names
        if hasParameter(name)
          App.(name + "UI").ValueText = struct_name + "." + name;
          loaded_names(end + 1) = name;  %#ok<AGROW>
        else
          missing_names(end + 1) = name;  %#ok<AGROW>
        end  % if
      end  % for

      if hasParameter("ZoneTiming")
        zone_timing = matchZoneTiming(params.ZoneTiming);
        if zone_timing ~= ""
          % Set the drop down without its callback, so that the plot is updated only once below.
          App.ZoneTimingUI.MainDropDown.Value = zone_timing;
          loaded_names(end + 1) = "ZoneTiming";
        else
          invalid_lines(end + 1) = mus2.CodeUtil.i18n("Invalid value:") + " ZoneTiming";
        end  % if
      else
        missing_names(end + 1) = "ZoneTiming";
      end  % if

      if isempty(loaded_names)
        App.StatusUI.ValueString = [mus2.CodeUtil.i18n("No parameters found in") + " " + struct_name; invalid_lines];

        return

      end  % if

      load_line = mus2.CodeUtil.i18n("Loaded from") + " " + struct_name + ".";
      if not(isempty(missing_names))
        load_line = load_line + " " + mus2.CodeUtil.i18n("Not found:") + " " + join(missing_names, ", ");
      end  % if

      App.AppParameterStructName = struct_name;
      update_timing_fields(App)
      update_plot(App, StatusPrefix=[load_line; invalid_lines])

      function tf = hasParameter(name)
        tf = (isstruct(params) && isfield(params, name)) || (isobject(params) && isprop(params, name));
      end  % nested function

      function zone_timing = matchZoneTiming(value)
        % Permissive matching: case-insensitive, and a unique partial match ("stop").
        % Returns "" if the value does not match.
        zone_timing = "";
        if not((isstring(value) && isscalar(value)) || (ischar(value) && isrow(value)))

          return

        end  % if
        try
          zone_timing = string(validatestring(value, ["StopDuration", "ZoneStartTime"]));
        catch
          % No match or an ambiguous match.
        end  % try, catch
      end  % nested function
    end  % function

    function load_app_parameters(App, file_name, struct_name)
      %%
      % At launch: evaluate the parameter file in the base workspace and load the struct.
      % Lenient, unlike the Abstract Motor Efficiency App: instead of an error, issue a warning
      % (so that scripts can detect it) and show the message in the status area.
      if file_name ~= ""
        file_path = findParameterFile(file_name);
        if file_path == ""
          report_launch_problem(App, "InvalidAppParameterFileName", ...
            mus2.CodeUtil.i18n("Parameter file not found:") + " " + file_name)

          return

        end  % if
        try
          % Selecting the file evaluates it in the base workspace (the component's callback,
          % which returns to the current folder also if the file throws).
          App.StructParameterUI.ParameterFileFullPath = file_path;
        catch exception
          report_launch_problem(App, "AppParameterFileFailed", ...
            mus2.CodeUtil.i18n("Evaluation of the parameter file failed:") + " " + file_name + newline + exception.message)

          return

        end  % try, catch
        if struct_name == ""
          report_launch_problem(App, "AppParameterStructNameIsRequired", ...
            mus2.CodeUtil.i18n("AppParameterStructName is required to load the parameter file. Select a variable name and click Get."))

          return

        end  % if
      end  % if

      if struct_name == ""

        return

      end  % if

      % Show the name in the drop down, as if the user had chosen it. The component's callback
      % enables the Get button. Only a variable name or a field path is shown; for another text,
      % the load below reports it. (The component does not evaluate such a text either.)
      struct_name_ui = App.StructParameterUI.StructNameDropDownUI;
      if mus2.CodeUtil.isVariableNameOrFieldPath(struct_name)
        if not(any(struct_name_ui.Items == struct_name))
          struct_name_ui.Items(end + 1) = struct_name;
        end  % if
        struct_name_ui.Value = struct_name;
      end  % if

      loadParametersFromBaseWorkspace(App, StructName=struct_name)
    end  % function

    function select_launch_block(App, block_path)
      %%
      % At launch: select the model of the block (found on the MATLAB path) and the block in the
      % block selector. Nothing is written to the block. Lenient, as load_app_parameters: a
      % problem gives a warning and a message in the status area instead of an error.
      if block_path == ""

        return

      end  % if

      model_name = extractBefore(block_path, "/");
      if ismissing(model_name) || model_name == ""
        report_launch_problem(App, "InvalidBlockPath", ...
          mus2.CodeUtil.i18n("Invalid block path:") + " " + block_path)

        return

      end  % if

      model_file = findModelFile(model_name);
      if model_file == ""
        report_launch_problem(App, "ModelNotFound", ...
          mus2.CodeUtil.i18n("Model not found:") + " " + model_name)

        return

      end  % if

      try
        App.SelectorUI.ModelFileFullPath = model_file;
        App.SelectorUI.BlockPath = block_path;
      catch exception
        % Do not leave another block of the model selected, which Set would write to.
        block_path_ui = App.SelectorUI.BlockPathDropDownUI;
        if any(block_path_ui.Items == "")
          block_path_ui.Value = "";
        end  % if
        report_launch_problem(App, "InvalidBlockPath", ...
          mus2.CodeUtil.i18n("Block not selected:") + " " + block_path + newline + exception.message)

      end  % try, catch
    end  % function

    function report_launch_problem(App, id, msg)
      %%
      warning(App.errorID + id, "%s", msg)
      App.StatusUI.ValueString = [splitlines(msg); App.StatusUI.ValueString];
    end  % function

    function set_block_parameters(App)
      %%
      % "Set" button: write the result, x = t and f = v(t), to the selected block.
      % - First update, as the Update button, so that the block gets what the plots show. If the
      %   parameters are invalid, nothing is written.
      % - The numbers are written as text (15 significant digits), so that the model does not
      %   depend on the base workspace. The units of the block are not changed.
      % - Smooth interpolation and nearest extrapolation (v stays 0 outside the profile).
      % Lenient: never throws; the result is reported in the status area.
      block_path = App.SelectorUI.BlockPath;
      if block_path == ""

        return

      end  % if

      not_set_text = mus2.CodeUtil.i18n("Not set to the block:") + " " + block_path;
      update_plot(App)
      if not(App.last_update_ok)
        App.StatusUI.ValueString = [not_set_text; App.StatusUI.ValueString];

        return

      end  % if

      timed_profile = mus2.sim.SpeedProfile.spliceZones(App.ZoneData.Table1);
      t_texts = compose("%.15g", timed_profile.TDerived');
      v_texts = compose("%.15g", timed_profile.VRefined');
      % The blocks require strictly ascending breakpoints; check them after the rounding.
      if not(issorted(str2double(t_texts), "strictascend"))
        App.StatusUI.ValueString = [not_set_text; mus2.CodeUtil.i18n("The times are not strictly ascending.")];

        return

      end  % if
      t_text = "[" + join(t_texts, " ") + "]";
      v_text = "[" + join(v_texts, " ") + "]";

      try
        if get_param(block_path, "BlockType") == "Lookup_n-D"
          % Simulink 1-D Lookup Table block. Setting "Akima spline" changes the extrapolation to
          % "Linear"; "Clip" corresponds to "nearest".
          set_param(block_path, "BreakpointsForDimension1", t_text, "Table", v_text, ...
            "InterpMethod", "Akima spline")
          set_param(block_path, "ExtrapMethod", "Clip")
        elseif get_param(block_path, "MaskType") == "PS Lookup Table (1D)"
          set_param(block_path, "x", t_text, "f", v_text, ...
            "interp_method", "simscape.enum.interpolation.smooth", ...
            "extrap_method", "simscape.enum.extrapolation.nearest")
        else
          App.StatusUI.ValueString = [not_set_text; mus2.CodeUtil.i18n("Not a lookup table block.")];

          return

        end  % if
      catch exception
        App.StatusUI.ValueString = [not_set_text; splitlines(string(exception.message))];

        return

      end  % try, catch

      App.StatusUI.ValueString = [mus2.CodeUtil.i18n("Set to the block:") + " " + block_path; App.StatusUI.ValueString];
    end  % function

    function auto_update_plot(App)
      %%
      if App.UpdateButtonUI.CheckBoxUI.Value

        update_plot(App)

      end  % if
    end  % function

    function update_plot(App, NameValuePair)
      %%
      % last_update_ok is false if the parameters are invalid (the last valid result is kept).
      arguments (Input)
        App
        NameValuePair.StandAloneFigure (1,1) logical = false
        % Lines shown before the result in the status area (e.g. the report of "Get").
        NameValuePair.StatusPrefix (:,1) string = string.empty(0, 1)
      end  % arguments
      status_prefix = NameValuePair.StatusPrefix;
      App.last_update_ok = false;

      % On an error, show it in the status area and keep the last valid result:
      % the plots and the derived values are not changed.
      invalid_field_names = get_invalid_field_names(App);
      if not(isempty(invalid_field_names))
        App.StatusUI.ValueString = [status_prefix; mus2.CodeUtil.i18n("Invalid value:") + " " + join(invalid_field_names, ", ")];

        return

      end  % if

      try
        zone_data = compute_zone_data(App);
      catch exception
        App.StatusUI.ValueString = [status_prefix; splitlines(string(exception.message))];

        return

      end  % try, catch

      App.ZoneData = zone_data;
      update_derived_parameters(App)
      App.StatusUI.ValueString = [status_prefix; mus2.CodeUtil.i18n("OK")];
      App.last_update_ok = true;

      if NameValuePair.StandAloneFigure
        mus2.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData);
      else
        mus2.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData, ...
          Plot="Position", ParentAxes=App.PositionAxesUI.MainAxes);
        mus2.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=App.ZoneData, ...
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
      zone_data = mus2.sim.SpeedProfile.buildZoneData(name_value_cell{:});

    end  % function

    function zone_timing_changed(App)
      %%
      update_timing_fields(App)
      auto_update_plot(App)
    end  % function

    function select_zone_timing(App, zone_timing)
      %%
      % Click on the checkbox icon of a timing field: select its zone timing, as the drop down.
      % Clicking the icon of the selected zone timing does nothing (like a radio button).
      if App.ZoneTimingUI.Value ~= zone_timing
        % Setting Value runs zone_timing_changed.
        App.ZoneTimingUI.Value = zone_timing;
      end  % if
    end  % function

    function update_timing_fields(App)
      %%
      % The checkbox icon of the timing field of the selected zone timing is checked.
      % Both timing fields stay editable, so that the user can prepare the value of the other mode.
      % Only the option of the selected mode is passed to getTimedProfile (see compute_zone_data).
      is_stop_duration = App.ZoneTimingUI.Value == "StopDuration";
      App.StopDurationUI.Checked = is_stop_duration;
      App.ZoneStartTimeUI.Checked = not(is_stop_duration);
    end  % function

    function names = get_invalid_field_names(App)
      %%
      % Names of the parameter fields whose text cannot be evaluated. For such a field,
      % DoubleValueUI keeps the last valid value, which must not be used silently.

      arguments (Output)
        names (1,:) string
      end  % arguments

      field_uis = [App.HorizontalPositionUI, App.SpeedProfileUI, App.ZeroSpeedThresholdUI, App.MaxStepUI];
      field_names = [ ...
        mus2.CodeUtil.i18n("Horizontal position"), mus2.CodeUtil.i18n("Speed"), ...
        mus2.CodeUtil.i18n("Zero speed threshold"), mus2.CodeUtil.i18n("Maximum step")];
      if App.ZoneTimingUI.Value == "StopDuration"
        field_uis(end + 1) = App.StopDurationUI;
        field_names(end + 1) = mus2.CodeUtil.i18n("Stop duration");
      else
        field_uis(end + 1) = App.ZoneStartTimeUI;
        field_names(end + 1) = mus2.CodeUtil.i18n("Zone start time");
      end  % if

      names = field_names([field_uis.hasError]);

    end  % function

    function update_derived_parameters(App)
      %%
      % Number of zones, the start and end times of each zone, and the total time of ZoneData.
      % A summary of the joined profile (the table of getTimedProfile): the number of time
      % points, and the maximum and average speeds. The arrays themselves are not shown as text.
      num_zones = numel(App.ZoneData);
      t_start = arrayfun(@(zone) zone.Table1.TDerived(1), App.ZoneData);
      t_end = arrayfun(@(zone) zone.Table1.TDerived(end), App.ZoneData);
      timed_profile = mus2.sim.SpeedProfile.spliceZones(App.ZoneData.Table1);
      distance = timed_profile.XRefined(end) - timed_profile.XRefined(1);
      duration = timed_profile.TDerived(end) - timed_profile.TDerived(1);

      App.NumberOfZonesUI.ValueText = string(num_zones);
      App.ZoneStartTimesUI.ValueText = mus2.CodeUtil.stringify(round(t_start, App.display_decimals));
      App.ZoneEndTimesUI.ValueText = mus2.CodeUtil.stringify(round(t_end, App.display_decimals));
      App.TotalTimeUI.ValueText = mus2.CodeUtil.stringify(round(t_end(end), App.display_decimals));
      App.NumberOfTimePointsUI.ValueText = string(height(timed_profile));
      App.MaxSpeedUI.ValueText = mus2.CodeUtil.stringify(round(max(timed_profile.VRefined), App.display_decimals));
      App.AverageSpeedUI.ValueText = mus2.CodeUtil.stringify(round(distance / duration, App.display_decimals));
    end  % function

  end  % methods
end  % classdef

% -----------------------------------------------------------------------------
% Local functions

function file_path = findParameterFile(file_name)
% Full path of a parameter file, or "" if it is not found.
% - A name relative to the current folder, or a full path: as is (the current folder first).
% - A name without a folder that is not in the current folder: the file on the MATLAB path that
%   MATLAB would run (which). A name with a folder is not searched on the path.
if isfile(file_name)
  file_info = dir(file_name);
  file_path = string(fullfile(file_info.folder, file_info.name));

  return

end  % if

file_path = "";
if fileparts(file_name) ~= ""

  return

end  % if

found_path = string(which(file_name));
% which also returns, e.g., "built-in (...)" or a class folder; accept only a script file.
if isscalar(found_path) && isfile(found_path) && endsWith(found_path, [".m", ".mlx"])
  file_path = found_path;
end  % if
end  % function

function file_path = findModelFile(model_name)
% Full path of the model file that MATLAB would load for a model name, or "" if it is not found.
found_path = string(which(model_name));
% which also returns, e.g., a function file of the same name; accept only a model file.
if isscalar(found_path) && isfile(found_path) && endsWith(found_path, [".slx", ".mdl"])
  file_path = found_path;
else
  file_path = "";
end  % if
end  % function
