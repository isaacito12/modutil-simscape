function App = apptest_MixedLayout_1_row_major
% Create a column grid and add UI components row by row, which
% is the row-major placement of components.

% Copyright 2025 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

common_height = mus2.AppUtil.Constant.Height{"oneline++"}*2;

main_figure = uifigure(Visible="off");
main_figure.Position(3) = 600;  % width
main_figure.Position(4) = 320;  % height

main_vertical_container = mus2.AppUtil.VerticalContainer(main_figure);  % !test-target

% -----------------------------------------------------------------------------
horizontal_container = mus2.AppUtil.HorizontalContainer(addVerticalGridLayout(main_vertical_container));  % !test-target

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 1";
label_ui.HighlightBackground = "on";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 2";
label_ui.HighlightBackground = "off";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 3";
label_ui.HighlightBackground = "on";

% -----------------------------------------------------------------------------
horizontal_container = mus2.AppUtil.HorizontalContainer(addVerticalGridLayout(main_vertical_container));  % !test-target

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.ComponentHeight = common_height;
label_ui.VerticalAlignment = "center";
label_ui.Text = "Test 4";
label_ui.HighlightBackground = "off";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.ComponentHeight = common_height;
label_ui.VerticalAlignment = "top";
label_ui.Text = "Test 5";
label_ui.HighlightBackground = "on";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.ComponentHeight = common_height;
label_ui.VerticalAlignment = "bottom";
label_ui.Text = "Test 6";
label_ui.HighlightBackground = "off";

% -----------------------------------------------------------------------------
horizontal_container = mus2.AppUtil.HorizontalContainer(addVerticalGridLayout(main_vertical_container));  % !test-target

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 7";
label_ui.HighlightBackground = "on";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 8";
label_ui.HighlightBackground = "off";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(horizontal_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "Test 9";
label_ui.HighlightBackground = "on";

%%
movegui(main_figure, "center")
main_figure.Visible = "on";
drawnow
if nargout > 0
  App = struct;
  App.MainFigure = main_figure;
end  % if
end  % function
