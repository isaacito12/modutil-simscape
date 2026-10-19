function App = DemoApp_DoubleValueUI_4_checkbox_click

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

main_figure = uifigure(Visible="off");
main_figure.Theme = "light";

app_window = mus1.AppUtil.AppWindow(main_figure, SourceFile=mfilename);
app_window.Name = "Test";
app_window.Width = 500;
app_window.Height = 200;

app_v_container = app_window.MainVerticalContainer;

% -----------------------------------------------------------------------------
% !test-target

% The selected item of the drop down decides which DoubleValueUI is checked.
% Clicking the checkbox icon of a DoubleValueUI selects its item in the drop down.

v_layout = addVerticalGridLayout(app_v_container);

dropdown_ui = mus1.AppUtil.Component.DropDown(v_layout);
dropdown_ui.Items = ["A", "B", "C"];
dropdown_ui.Value = "A";
dropdown_ui.ValueChangedCallback = @react_DropDown_ValueChanged;

% -----------------------------------------------------------------------------
% !test-target

v_layout = addVerticalGridLayout(app_v_container);

dvalue_ui_1 = mus1.AppUtil.Component.DoubleValueUI(v_layout);
dvalue_ui_1.NameText = mus1.CodeUtil.i18n("Double value A");
dvalue_ui_1.ValueText = "1.2";
dvalue_ui_1.AlertIconMode = "checkbox";
dvalue_ui_1.CheckboxClickedCallback = @() select_item("A");
dvalue_ui_1.CheckboxTooltip = mus1.CodeUtil.i18n("Click to select A.");

% -----------------------------------------------------------------------------
% !test-target

v_layout = addVerticalGridLayout(app_v_container);

dvalue_ui_2 = mus1.AppUtil.Component.DoubleValueUI(v_layout);
dvalue_ui_2.NameText = mus1.CodeUtil.i18n("Double value B");
dvalue_ui_2.ValueText = "[0, 2*pi]";
dvalue_ui_2.AlertIconMode = "checkbox";
dvalue_ui_2.CheckboxClickedCallback = @() select_item("B");
dvalue_ui_2.CheckboxTooltip = mus1.CodeUtil.i18n("Click to select B.");

% -----------------------------------------------------------------------------
% !test-target

v_layout = addVerticalGridLayout(app_v_container);

dvalue_ui_3 = mus1.AppUtil.Component.DoubleValueUI(v_layout);
dvalue_ui_3.NameText = mus1.CodeUtil.i18n("Double value C");
dvalue_ui_3.ValueText = "magic(2)";
dvalue_ui_3.AlertIconMode = "checkbox";
dvalue_ui_3.CheckboxClickedCallback = @() select_item("C");
dvalue_ui_3.CheckboxTooltip = mus1.CodeUtil.i18n("Click to select C.");

% -----------------------------------------------------------------------------
dvalue_uis = [dvalue_ui_1, dvalue_ui_2, dvalue_ui_3];

% The number of drop down changes, for testing that a click on the checked icon changes nothing.
num_dropdown_changes = 0;

% Set the initial state from the initial value of the drop down.
react_DropDown_ValueChanged
num_dropdown_changes = 0;

% -----------------------------------------------------------------------------
movegui(main_figure, "center")
main_figure.Visible = "on";
drawnow
if nargout > 0
  App = struct;
  App.Window = app_window;
  App.DropDown = dropdown_ui;
  App.DoubleValueUI_1 = dvalue_ui_1;
  App.DoubleValueUI_2 = dvalue_ui_2;
  App.DoubleValueUI_3 = dvalue_ui_3;
  App.getNumDropDownChanges = @() num_dropdown_changes;
end  % if

  function select_item(item)
    % Select the item in the drop down, as a radio button: clicking the checked icon does nothing.
    if dropdown_ui.Value ~= item
      % This runs react_DropDown_ValueChanged.
      dropdown_ui.Value = item;
    end  % if
  end  % nested function

  function react_DropDown_ValueChanged
    % Check the DoubleValueUI of the selected item, and uncheck the others.
    num_dropdown_changes = num_dropdown_changes + 1;
    is_checked = dropdown_ui.Value == dropdown_ui.Items;
    for k = 1:numel(dvalue_uis)
      dvalue_uis(k).Checked = is_checked(k);
    end  % for
  end  % nested function
end  % function
