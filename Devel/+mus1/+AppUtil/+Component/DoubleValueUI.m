classdef DoubleValueUI < mus1.AppUtil.Component.ComponentBase
  % UI component for a value of type double with name, value, info, and side note.
  %
  % This component supports using a variable in the base workspace.
  %
  % The alert icon next to the name shows an error icon when the value text is invalid.
  % Set AlertIconMode to "checkbox" to show a checked or unchecked icon according to Checked.
  % The error icon takes precedence over the checkbox icon.
  % By default, the checkbox icon is for display only: it has no tooltip, and clicking it does nothing.
  % Set CheckboxClickedCallback to run a function when the checkbox icon is clicked, and
  % CheckboxTooltip to show a tooltip on it. Clicking does not change Checked: the callback decides.

  % Copyright 2025-2026 The MathWorks, Inc.

  properties
    errorID (1,1) string = "DoubleValueUI:"

    double_value (1,:) mus1.CodeUtil.DoubleValue

    NameText (1,1) string = "Double value"
    NameInInfo (1,1) string = ""
  end  % properties
  properties (Dependent)
    ValueText (1,1) string = ""
  end  % properties
  properties
    ReadOnlyValueText (1,1) logical = false
  end  % properties
  properties (Dependent)
    InfoText (1,1) string

    hasError (1,1) logical
  end  % properties
  properties
    SideNote (1,1) string
  end  % properties
  properties (Dependent)
    MainDoubleValue (1,:) double
  end  % properties
  properties
    ComponentHeight (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = mus1.AppUtil.Constant.Height{"oneline++"}

    NameUIWidth (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = mus1.AppUtil.Constant.Width{"unitwidth"} * 14
    AlertUIWidth (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = 30
    ValueUIWidth (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = "1x"
    InfoUIWidth (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = mus1.AppUtil.Constant.Width{"unitwidth"} * 10
    SideNoteUIWidth (1,:) {mus1.CodeUtil.mustBeTextOrPositiveNumber} = 1

    % "error"   : The alert icon appears only when the value text is invalid.
    % "checkbox": The alert icon always appears and shows Checked. The error icon takes precedence.
    AlertIconMode (1,1) string {mustBeMember(AlertIconMode, ["error", "checkbox"])} = "error"

    % Used only when AlertIconMode is "checkbox".
    Checked (1,1) logical = false

    % Used only when AlertIconMode is "checkbox" and the value text is valid.
    % The callback runs when the checkbox icon is clicked. It does not change Checked by itself.
    CheckboxClickedCallback {mus1.CodeUtil.mustBeFunctionHandleOrEmpty} = []

    % Used only when AlertIconMode is "checkbox" and the value text is valid.
    CheckboxTooltip (1,1) string = ""

    NameUI mus1.AppUtil.Component.Label
    AlertUI mus1.AppUtil.Graphics.Image
    ValueTextUI mus1.AppUtil.Component.EditField
    InfoUI mus1.AppUtil.Component.EditField
    SideNoteUI mus1.AppUtil.Component.Label

    ValueChangedCallback {mus1.CodeUtil.mustBeFunctionHandleOrEmpty} = []
  end  % properties
  properties

    main_h_container mus1.AppUtil.HorizontalContainer

    name_layout matlab.ui.container.GridLayout
    alert_layout matlab.ui.container.GridLayout
    value_layout matlab.ui.container.GridLayout
    info_layout matlab.ui.container.GridLayout
    sidenote_layout matlab.ui.container.GridLayout

    initialized (1,1) logical = false

    % The Reporting property is for testing purpose only.
    %
    % To see outputs from the class constructor, set Reporting to "on" here.
    % Setting Reporting to "on" in other ways does not enable reporting in the constructor.
    Reporting (1,1) matlab.lang.OnOffSwitchState = "off"
  end  % properties
  properties (Access=private)
    % The error message of the current value text. "" means no error.
    error_message (1,1) string = ""
  end  % properties

  events (HasCallbackProperty, NotifyAccess=protected)
    % DoubleValueChanged event adds DoubleValueChangedFcn property to this class.
    DoubleValueChanged
  end  % events

  methods (Access=protected)

    function setup(component)
      %%
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      setup@mus1.AppUtil.Component.ComponentBase(component)

      component.double_value = mus1.CodeUtil.DoubleValue;

      component.main_h_container = mus1.AppUtil.HorizontalContainer(component.main_grid);

      % ------------------------------------------------------------------------
      %  Name

      component.name_layout = addHorizontalGridLayout(component.main_h_container, Width="fit");

      component.NameUI = mus1.AppUtil.Component.Label(component.name_layout);
      component.NameUI.ComponentHeight = component.ComponentHeight;
      component.NameUI.ComponentWidth = component.NameUIWidth;
      component.NameUI.Text = mus1.CodeUtil.i18n("Double value");

      % ------------------------------------------------------------------------
      %  Alert

      component.alert_layout = addHorizontalGridLayout(component.main_h_container, Width="fit");

      component.AlertUI = mus1.AppUtil.Graphics.Image(component.alert_layout);
      component.AlertUI.ComponentHeight = component.ComponentHeight;
      component.AlertUI.ComponentWidth = component.AlertUIWidth;

      % Hide the error icon until an error occurs.
      updateAlertUI(component)

      % ------------------------------------------------------------------------
      % Value

      component.value_layout = addHorizontalGridLayout(component.main_h_container);

      component.ValueTextUI = mus1.AppUtil.Component.EditField(component.value_layout);
      component.ValueTextUI.ComponentHeight = component.ComponentHeight;
      component.ValueTextUI.ValueChangedCallback = @() react_ValueTextUI_ValueChanged(component);

      % ------------------------------------------------------------------------
      % Info

      component.info_layout = addHorizontalGridLayout(component.main_h_container, Width="fit");

      component.InfoUI = mus1.AppUtil.Component.EditField(component.info_layout);
      component.InfoUI.ComponentWidth = component.InfoUIWidth;
      component.InfoUI.ComponentHeight = component.ComponentHeight;
      component.InfoUI.ReadOnly = "on";
      component.InfoUI.MainEditField.Value = "";

      % ------------------------------------------------------------------------
      % SideNote

      component.sidenote_layout = addHorizontalGridLayout(component.main_h_container, Width="fit");

      component.SideNoteUI = mus1.AppUtil.Component.Label(component.sidenote_layout);
      component.SideNoteUI.ComponentWidth = 10;  % Width gets updated later.
      component.SideNoteUI.Text = "";

    end  % function

    function update(component)
      %%
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      update@mus1.AppUtil.Component.ComponentBase(component)
      if component.initialized
        regular_update(component)

        return

      end  % if
      first_update(component)
      regular_update(component)
      component.initialized = true;
    end  % function

    function regular_update(component)
      %%
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation("1")
      end  % if

      if component.NameInInfo == ""
        component.NameInInfo = component.NameText;
      end  % if

      % Follow the changes in AlertIconMode, Checked, CheckboxClickedCallback, and CheckboxTooltip.
      updateAlertUI(component)

      if strlength(component.InfoText) > 0
        % Show the Info UI.
        component.info_layout.ColumnWidth{1} = component.InfoUIWidth;
        component.InfoUI.ComponentWidth = component.InfoUIWidth;
        component.InfoUI.MainEditField.Tooltip = component.InfoText;
      else
        % Hide the Info UI.
        component.info_layout.ColumnWidth{1} = 0;
        component.InfoUI.MainEditField.Tooltip = "";
      end  % if

      % Side-note UI
      if component.SideNoteUIWidth > 0
        % Show the side-note UI.
        component.sidenote_layout.ColumnWidth{1} = component.SideNoteUIWidth;
        component.SideNoteUI.ComponentWidth = component.SideNoteUIWidth;
      else
        % Hide the side-note UI.
        component.sidenote_layout.ColumnWidth{1} = 0;
      end  % if

      if component.HighlightBackground
        component.NameUI.HighlightBackground = "on";
        component.AlertUI.HighlightBackground = "on";
        component.ValueTextUI.HighlightBackground = "on";
        component.InfoUI.HighlightBackground = "on";
        component.SideNoteUI.HighlightBackground = "on";
        switch component.ThemeNameForBackGroundHighlight
          case "light"
            component.main_h_container.BaseGridLayout.BackgroundColor = component.LightThemeBackGroundColor;
          case "dark"
            component.main_h_container.BaseGridLayout.BackgroundColor = component.DarkThemeBackGroundColor;
        end  % switch
      end  % if
    end  % function

    function first_update(component)
      %%
      % This function is called only once after the setup finished and
      % public properties have been updated with the user-specified values.
      % Use this method to freeze property values based on the user-specified values.
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      component.main_h_container.BaseGridLayout.RowHeight = component.ComponentHeight;

      component.NameUI.ComponentHeight = component.ComponentHeight;
      component.NameUI.ComponentWidth = component.NameUIWidth;
      component.NameUI.MainLabel.Text = component.NameText;

      component.AlertUI.ComponentHeight = component.ComponentHeight;

      component.ValueTextUI.ComponentHeight = component.ComponentHeight;
      if component.ReadOnlyValueText
        component.ValueTextUI.ReadOnly = "on";
      end  % if

      component.InfoUI.ComponentHeight = component.ComponentHeight;
      component.InfoUI.ComponentWidth = component.InfoUIWidth;

      component.SideNoteUI.ComponentHeight = component.ComponentHeight;
      component.SideNoteUI.ComponentWidth = component.SideNoteUIWidth;
    end  % function

  end  % methods

  methods

    % --------------------------------------------------------------------------
    % get or set MainDoubleValue

    function x = get.MainDoubleValue(component)
      arguments (Output)
        x double
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      x = component.double_value.MainDoubleValue;
      updateInfoUI(component)
    end  % function

    function set.MainDoubleValue(component, x)
      arguments (Input)
        component
        x (1,:) double
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      try
        component.double_value.MainDoubleValue = x;
      catch exception
        handleValueError(component, exception)

        return

      end  % try, catch
      clearValueError(component)

      % Convert to a single text such as "[1, 2]". string(x) would make a string array for a non-scalar x.
      component.ValueText = mus1.CodeUtil.stringify(x);
    end  % function

    % --------------------------------------------------------------------------
    % get hasError

    function true_or_false = get.hasError(component)
      %%
      arguments (Output)
        true_or_false (1,1) logical
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      true_or_false = component.error_message ~= "";
    end  % function

    % --------------------------------------------------------------------------
    % get or set ValueText

    function str = get.ValueText(component)
      %%
      % Return the content of the value UI.
      % It is a string representing a number or an expression.
      arguments (Output)
        str string
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      str = component.ValueTextUI.MainEditField.Value;
    end  % function

    function set.ValueText(component, str)
      %%
      arguments (Input)
        component
        str string
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      try
        component.double_value.ValueText = str;

      catch exception
        handleValueError(component, exception)

        return

      end  % try, catch
      clearValueError(component)

      % This assignment avoids triggering the react_ValueTextUI_ValueChanged callback.
      component.ValueTextUI.MainEditField.Value = str;

      % Show the tooltip because the width of the ValueTextUI may be shorter than its content.
      component.ValueTextUI.MainEditField.Tooltip = str;

      updateInfoUI(component)
    end  % function

  end  % methods
  methods (Access=private)

    function react_ValueTextUI_ValueChanged(component)
      %%
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      current_value_text = component.ValueTextUI.MainEditField.Value;
      try
        component.double_value.ValueText = current_value_text;
      catch exception
        handleValueError(component, exception)

        return

      end  % try, catch
      clearValueError(component)

      component.ValueTextUI.MainEditField.Tooltip = current_value_text;

      updateInfoUI(component)

      if not(isempty(component.ValueChangedCallback))
        % Call the user-specified callback.
        component.ValueChangedCallback()
      end

      notify(component, "DoubleValueChanged")
      % Make sure to define DoubleValueChanged event.

    end  % function

    function handleValueError(component, exception)
      %%
      % Throw the exception if the component is not in a figure. Otherwise, show the error icon.
      main_fig = ancestor(component, "figure");
      if isempty(main_fig)
        id = component.errorID + exception.identifier;

        throw(MException(id, exception.message))

      end  % if
      component.error_message = exception.message;
      updateAlertUI(component)
    end  % function

    function clearValueError(component)
      %%
      component.error_message = "";
      updateAlertUI(component)
    end  % function

    function updateAlertUI(component)
      %%
      % Show the error icon, the checkbox icon, or no icon
      % according to the error message, AlertIconMode, and Checked.
      % This is the only method which changes the AlertUI.
      if component.error_message ~= ""
        msg = component.error_message;
        component.AlertUI.ImageSource = which("mus-icon-error.svg");
        component.AlertUI.MainImage.Visible = "on";
        component.AlertUI.MainImage.Tooltip = msg + mus1.CodeUtil.i18n(" (Click the icon to copy the message to clipboard.)");
        component.AlertUI.ImageClickedCallback = @() clipboard("copy", msg);
      elseif component.AlertIconMode == "checkbox"
        if component.Checked
          component.AlertUI.ImageSource = which("mus-icon-checkbox-checked.svg");
        else
          component.AlertUI.ImageSource = which("mus-icon-checkbox-unchecked.svg");
        end  % if
        component.AlertUI.MainImage.Visible = "on";
        % By default (empty CheckboxTooltip and CheckboxClickedCallback),
        % the checkbox icon has no tooltip, and clicking it does nothing.
        component.AlertUI.MainImage.Tooltip = component.CheckboxTooltip;
        component.AlertUI.ImageClickedCallback = component.CheckboxClickedCallback;
      else
        component.AlertUI.MainImage.Visible = "off";
        component.AlertUI.MainImage.Tooltip = "";
        component.AlertUI.ImageClickedCallback = [];
      end  % if
    end  % function

  end  % methods
  methods

    function updateInfoUI(component)
      %%
      % Update the InfoUI using the current double_value.DoubleValue.
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if

      dbl_val = component.double_value.MainDoubleValue;
      squashed_value_text = mus1.CodeUtil.squashCodeText(mus1.CodeUtil.stringify(dbl_val));

      % The data in ValueUI is of type double.
      squashed_current_value_text = mus1.CodeUtil.squashCodeText(component.ValueTextUI.MainEditField.Value);
      if squashed_value_text ~= squashed_current_value_text
        component.InfoText = squashed_value_text;
      else
        component.InfoText = "";
      end  % if
    end  % function

    % --------------------------------------------------------------------------
    % get or set InfoText

    function str = get.InfoText(component)
      %%
      arguments (Output)
        str string
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      str = component.InfoUI.Value;
    end  % function

    function set.InfoText(component, NewInfoText)
      %%
      arguments (Input)
        component
        NewInfoText string
      end  % arguments
      if component.Reporting
        mus1.FileUtil.displayTimeAndFileLocation
      end  % if
      component.InfoUI.Value = NewInfoText;
      if NewInfoText == ""
        % Hide the Info UI.
        component.info_layout.ColumnWidth{1} = 0;
      else
        % Show the Info UI.
        component.info_layout.ColumnWidth{1} = component.InfoUIWidth;
      end  % if
    end  % function

  end  % methods
end  % classdef
