function App = apptest_EnabledButton_2_fit
% This test app directly uses uifigure.
% Component layout is done with AppUtilLayout.

% Copyright 2024-2025 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

main_figure = uifigure(Visible="off");
main_figure.Position(3) = 500;  % width
main_figure.Position(4) = 100;  % height

app_vertical_container = mus2.AppUtil.VerticalContainer(main_figure);

%% "fit" test

enabled_button_ui_1 = mus2.AppUtil.Component.EnabledButton(addVerticalGridLayout(app_vertical_container));  % !test-target
enabled_button_ui_1.MainFigure = main_figure;
enabled_button_ui_1.HorizontalAlignment = "left";
enabled_button_ui_1.HighlightBackground = "on";

enabled_button_ui_1.ButtonText = "Button text";
enabled_button_ui_1.ButtonUIWidth = "fit";
enabled_button_ui_1.ButtonWidth = "fit";

enabled_button_ui_1.CheckBoxText = "check box text";
enabled_button_ui_1.CheckBoxUIWidth = "fit";
enabled_button_ui_1.CheckBoxWidth = "fit";

enabled_button_ui_1.ButtonDisable = "on";


enabled_button_ui_2 = mus2.AppUtil.Component.EnabledButton(addVerticalGridLayout(app_vertical_container));  % !test-target
enabled_button_ui_2.MainFigure = main_figure;
enabled_button_ui_2.HorizontalAlignment = "left";
enabled_button_ui_2.HighlightBackground = "on";

enabled_button_ui_2.ButtonText = "Button text 2";
enabled_button_ui_2.ButtonUIWidth = "fit";
enabled_button_ui_2.ButtonWidth = "fit";

enabled_button_ui_2.CheckBoxText = "check box text 2";
enabled_button_ui_2.CheckBoxUIWidth = "fit";
enabled_button_ui_2.CheckBoxWidth = "fit";


enabled_button_ui_3 = mus2.AppUtil.Component.EnabledButton(addVerticalGridLayout(app_vertical_container));  % !test-target
enabled_button_ui_3.MainFigure = main_figure;
enabled_button_ui_3.HorizontalAlignment = "left";
enabled_button_ui_3.HighlightBackground = "on";

enabled_button_ui_3.ButtonText = "Button text three";
enabled_button_ui_3.ButtonUIWidth = "fit";
enabled_button_ui_3.ButtonWidth = "fit";

enabled_button_ui_3.CheckBoxText = "check box text three";
enabled_button_ui_3.CheckBoxUIWidth = "fit";
enabled_button_ui_3.CheckBoxWidth = "fit";

enabled_button_ui_3.ButtonEnable = "off";

%%
if not(isMATLABReleaseOlderThan("R2025a"))
  main_figure.Theme = "light";
end  % if

movegui(main_figure, "center")
main_figure.Visible = "on";
drawnow
if nargout > 0
  App = struct;
  App.MainFigure = main_figure;
  App.EnabledButtonUI = enabled_button_ui_3;
end % if
end  % function
