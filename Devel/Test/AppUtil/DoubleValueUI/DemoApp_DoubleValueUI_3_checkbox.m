function App = DemoApp_DoubleValueUI_3_checkbox

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

main_figure = uifigure(Visible="off");

if not(isMATLABReleaseOlderThan("R2025a"))
  main_figure.Theme = "light";
end  % if

app_window = mus1.AppUtil.AppWindow(main_figure, SourceFile=mfilename);
app_window.Name = "Test";
app_window.Width = 500;
app_window.Height = 200;

app_v_container = app_window.MainVerticalContainer;

% -----------------------------------------------------------------------------
% !test-target

% The selected item of the drop down decides which DoubleValueUI is checked.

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

% -----------------------------------------------------------------------------
% !test-target

v_layout = addVerticalGridLayout(app_v_container);

dvalue_ui_2 = mus1.AppUtil.Component.DoubleValueUI(v_layout);
dvalue_ui_2.NameText = mus1.CodeUtil.i18n("Double value B");
dvalue_ui_2.ValueText = "[0, 2*pi]";
dvalue_ui_2.AlertIconMode = "checkbox";

% -----------------------------------------------------------------------------
% !test-target

v_layout = addVerticalGridLayout(app_v_container);

dvalue_ui_3 = mus1.AppUtil.Component.DoubleValueUI(v_layout);
dvalue_ui_3.NameText = mus1.CodeUtil.i18n("Double value C");
dvalue_ui_3.ValueText = "magic(2)";
dvalue_ui_3.AlertIconMode = "checkbox";

% -----------------------------------------------------------------------------
dvalue_uis = [dvalue_ui_1, dvalue_ui_2, dvalue_ui_3];

% Set the initial state from the initial value of the drop down.
react_DropDown_ValueChanged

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
end  % if

  function react_DropDown_ValueChanged
    % Check the DoubleValueUI of the selected item, and uncheck the others.
    is_checked = dropdown_ui.Value == dropdown_ui.Items;
    for k = 1:numel(dvalue_uis)
      dvalue_uis(k).Checked = is_checked(k);
    end  % for
  end  % nested function
end  % function
