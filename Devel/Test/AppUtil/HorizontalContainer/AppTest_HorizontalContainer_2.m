function App = AppTest_HorizontalContainer_2

% Copyright 2026 The MathWorks, Inc.

arguments (Output)
  App struct
end  % arguments

main_figure = uifigure(Visible="off");
main_figure.Position(3) = 600;  % width
main_figure.Position(4) = 220;  % height

h_container = mus2.AppUtil.HorizontalContainer(main_figure);  % !test-target

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(h_container, Width=140));
label_ui.MainFigure = main_figure;
label_ui.Text = "test 1";
label_ui.HighlightBackground = "on";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(h_container));
label_ui.MainFigure = main_figure;
label_ui.Text = "test 2";
label_ui.HighlightBackground = "off";

label_ui = mus2.AppUtil.Component.Label(addHorizontalGridLayout(h_container, Width=100));
label_ui.MainFigure = main_figure;
label_ui.Text = "test 3";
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
