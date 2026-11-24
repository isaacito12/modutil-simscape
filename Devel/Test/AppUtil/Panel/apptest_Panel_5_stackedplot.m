function App = apptest_Panel_5_stackedplot

% Copyright 2025-2026 The MathWorks, Inc.

arguments (Output)
  App (:,1) struct
end  % arguments

main_figure = uifigure(Visible="off");
main_figure.Position(3) = 600;  % width
main_figure.Position(4) = 400;  % height

if not(isMATLABReleaseOlderThan("R2025a"))
  main_figure.Theme = "dark";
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

main_panel = panel_ui.MainPanel;

X = (0 : 1 : 10)';

% 11-by-3 integers between 1 and 100.
% Fixed values, not random, so that the screenshots are repeatable.
Y = [ ...
  57 40 93; ...
  51 79 45; ...
  2 32 91; ...
  78 57 6; ...
  89 87 19; ...
  37 44 5; ...
  62 81 68; ...
  8 15 60; ...
  37 71 54; ...
  94 71 5; ...
  66 22 57];

stackedplot(main_panel, X, Y);  % !test-target

end  % function
