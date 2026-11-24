function App = apptest_Panel_3_heatmap

% Copyright 2025-2026 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

main_figure = uifigure(Visible="off");
main_figure.Position(3) = 600;  % width
main_figure.Position(4) = 400;  % height

if not(isMATLABReleaseOlderThan("R2025a"))
  main_figure.Theme = "light";
end  % if

main_v_container = mus2.AppUtil.VerticalContainer(main_figure);

% -----------------------------------------------------------------------------

demo_data = build_gui(main_v_container);

% -----------------------------------------------------------------------------
movegui(main_figure, "center")
main_figure.Visible = "on";
drawnow
if nargout > 0
  App = struct;
  App.MainFigure = main_figure;
  App.Data = demo_data;
end  % if
end  % function

function Y = build_gui(v_container)
%%
arguments (Input)
  v_container (1,1) mus2.AppUtil.VerticalContainer
end  % arguments

arguments (Output)
  % The plotted data. This is for the test to check that the data are repeatable.
  Y (:,:) double
end  % arguments

v_layout = addVerticalGridLayout(v_container);
panel_ui = mus2.AppUtil.Graphics.Panel(v_layout);  % !test-target
panel_ui.ComponentHeight = 390;
panel_ui.HighlightBackground = "on";

main_panel = panel_ui.MainPanel;

% Fixed values, not random, so that the screenshots are repeatable.
Y = [20 28 36; 63 28 51; 44 81 69; 79 96 72; 78 88 38];

hm = heatmap(main_panel, Y, Interpreter="latex");  % !test-target

title(hm, "Using heatmap in Panel")
end  % function
