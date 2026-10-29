classdef unittest_ElevationProfile_plotProfile < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % Direct data: base and refined profiles.
    DirectArgs = { ...
      "DataSource", "direct", ...
      "BaseHorizontalDistance", [0 50 100], ...
      "BaseGradePercent", [0 10 10], ...
      "RefinedHorizontalDistance", 0:10:100, ...
      "RefinedGradePercent", [0 2 4 6 8 10 10 10 10 10 10], ...
      "RefinedElevation", 0:0.5:5 }
  end  % properties

  methods (TestMethodSetup)

    function closeNewFigures(testcase)
      %%
      % Close the figures created by each test.
      figures_before = findall(groot, Type="figure");
      addTeardown(testcase, @() delete(setdiff(findall(groot, Type="figure"), figures_before)))
    end  % function

  end  % methods

  methods (Test)

    function test_newFigure_bothPlots(testcase)
      %%
      % Without ParentAxes: a new figure with a tiled layout of two plots.
      fig = mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:});
      verifyClass(testcase, fig, "matlab.ui.Figure")
      t_layout = findobj(fig, Type="tiledlayout");
      verifyNumElements(testcase, t_layout, 1)
      ax = findobj(t_layout, Type="axes");
      verifyEqual(testcase, sort(string(arrayfun(@(a) a.Title.String, ax, UniformOutput=false))), ...
        ["Elevation"; "Road grade"])
    end  % function

    function test_newFigure_show(testcase)
      %%
      % Show selects the plots.
      fig = mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, Show="elevation");
      ax = findobj(fig, Type="axes");
      verifyNumElements(testcase, ax, 1)
      verifyEqual(testcase, string(ax.Title.String), "Elevation")

      fig = mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, Show="grade");
      ax = findobj(fig, Type="axes");
      verifyNumElements(testcase, ax, 1)
      verifyEqual(testcase, string(ax.Title.String), "Road grade")
    end  % function

    function test_newFigure_noOutput(testcase)
      %%
      % Without an output argument, the figure is created and not returned.
      num_figures = numel(findall(groot, Type="figure"));
      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:});
      verifyEqual(testcase, numel(findall(groot, Type="figure")), num_figures + 1)
    end  % function

    function test_parentAxes_plotsIntoAxes(testcase)
      %%
      % With ParentAxes: the plot is in that axes, which is returned. Other axes stay.
      % Before, the axes and the other axes in its parent were deleted, and an output
      % argument was an error.
      fig = figure(Visible="off");
      other_ax = axes(fig, Position=[0.1 0.1 0.3 0.3]);
      ax = axes(fig, Position=[0.6 0.1 0.3 0.3]);
      h = mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="elevation");
      verifySameHandle(testcase, h, ax)
      verifyTrue(testcase, isvalid(other_ax))
      verifyEmpty(testcase, findobj(fig, Type="tiledlayout"))
      verifyEqual(testcase, string(ax.Title.String), "Elevation")
      line_obj = findobj(ax, Type="line");
      verifyNumElements(testcase, line_obj, 1)
      verifyEqual(testcase, line_obj.XData, 0:10:100)
      verifyEqual(testcase, line_obj.YData, 0:0.5:5)
    end  % function

    function test_parentAxes_uiaxesInGridLayout(testcase)
      %%
      % uiaxes in a grid layout (as in apps): no warning, and the axes keeps its cell.
      fig = uifigure(Visible="off");
      addTeardown(testcase, @() delete(fig))
      grid_layout = uigridlayout(fig, [1 2]);
      ax = uiaxes(grid_layout);
      ax.Layout.Column = 2;
      btn = uibutton(grid_layout);
      btn.Layout.Column = 1;
      h = verifyWarningFree(testcase, ...
        @() mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="grade"));
      verifySameHandle(testcase, h, ax)
      verifyTrue(testcase, isvalid(btn))
      verifyEqual(testcase, [ax.Layout.Row, ax.Layout.Column], [1 2])
      verifyEqual(testcase, string(ax.Title.String), "Road grade")
    end  % function

    function test_parentAxes_holdOff_replaces(testcase)
      %%
      % Hold off: the axes content is replaced, and hold stays off.
      ax = axes(figure(Visible="off"));
      plot(ax, 1:3, 1:3)
      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="elevation");
      verifyNumElements(testcase, findobj(ax, Type="line"), 1)
      verifyFalse(testcase, ishold(ax))
    end  % function

    function test_parentAxes_holdOn_adds(testcase)
      %%
      % Hold on: the plot is added to the axes content, and hold stays on.
      ax = axes(figure(Visible="off"));
      plot(ax, 1:3, 1:3)
      hold(ax, "on")
      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="elevation");
      verifyNumElements(testcase, findobj(ax, Type="line"), 2)
      verifyTrue(testcase, ishold(ax))
    end  % function

    function test_parentAxes_baseData(testcase)
      %%
      % PlotBaseData adds the base points to the road grade plot.
      ax = axes(figure(Visible="off"));
      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="grade");
      sc = findobj(ax, Type="scatter");
      verifyNumElements(testcase, sc, 1)
      verifyEqual(testcase, sc.XData, [0 50 100])
      verifyEqual(testcase, sc.YData, [0 10 10])

      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax, Show="grade", PlotBaseData=false);
      verifyEmpty(testcase, findobj(ax, Type="scatter"))
    end  % function

    function test_direct_units(testcase)
      %%
      % simscape.Value data: the labels show the units; the base data use the unit of the refined data.
      ax = axes(figure(Visible="off"));
      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ...
        RefinedHorizontalDistance = simscape.Value((0:10:100)/1000, "km"), ...
        BaseHorizontalDistance = simscape.Value([0 50 100], "m"), ...
        ParentAxes=ax, Show="grade");
      verifyEqual(testcase, string(ax.XLabel.String), "Horizontal position, x (km)")
      verifyEqual(testcase, findobj(ax, Type="scatter").XData, [0 0.05 0.1], AbsTol=1e-15)

      mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ...
        RefinedElevation = simscape.Value(0:0.5:5, "m"), ParentAxes=ax, Show="elevation");
      verifyEqual(testcase, string(ax.YLabel.String), "m")
    end  % function

    function test_table_defaultAndCustomProperties(testcase)
      %%
      % DataSource="table": the default table works (no base data without custom properties).
      ax = axes(figure(Visible="off"));
      mus2.sim.ElevationProfile.plotProfile(DataSource="table", ParentAxes=ax, Show="grade");
      verifyNumElements(testcase, findobj(ax, Type="line"), 1)
      verifyEmpty(testcase, findobj(ax, Type="scatter"))

      % With the custom properties of buildProfileTableFromBlock, the base data are plotted.
      tbl = table(simscape.Value([0; 50; 100], "m"), simscape.Value([0; 2.5; 7.5], "m"), [0; 10; 10], ...
        VariableNames = ["HorizontalDistance", "Elevation", "GradePercent"]);
      tbl = addprop(tbl, ["HorizontalDistance_value", "HorizontalDistance_unit", "RoadGradePercent"], ...
        ["table", "table", "table"]);
      tbl.Properties.CustomProperties.HorizontalDistance_value = [0 0.1];
      tbl.Properties.CustomProperties.HorizontalDistance_unit = "km";
      tbl.Properties.CustomProperties.RoadGradePercent = [0 10];
      mus2.sim.ElevationProfile.plotProfile(DataSource="table", ProfileTable=tbl, ParentAxes=ax, Show="grade");
      sc = findobj(ax, Type="scatter");
      verifyNumElements(testcase, sc, 1)
      verifyEqual(testcase, sc.XData, [0 100], AbsTol=1e-12)
      verifyEqual(testcase, string(ax.XLabel.String), "Horizontal position, x (m)")
    end  % function

    function errorcase_parentAxes_bothPlots(testcase)
      %%
      % One axes holds one plot.
      ax = axes(figure(Visible="off"));
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.plotProfile(testcase.DirectArgs{:}, ParentAxes=ax), ...
        "plotProfile:ParentAxesNeedsOnePlot")
      verifyEmpty(testcase, findobj(ax, Type="line"))
    end  % function

  end  % methods
end  % classdef
