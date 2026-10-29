classdef unittest_SpeedProfile_plotTimedProfile < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup_1(testcase)
      %%
      % Close all before test
      close all
      bdclose all
      evalin("base", "clearvars")

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAllAfterTest)
      function closeAllAfterTest
        % Close/delete all figure windows. This closes/deletes not only the test targets but also
        % all the other figure windows too to provide clean state for the next test.
        figs = findall(0, Type="Figure");
        if not(any(isempty(figs)))
          disp("Deleting figures (" + numel(figs) + ")")
          delete(figs)
        end  % if

        bdclose all

        % Do not clear variables in the base workspace at the end of a test
        % to make it easy to debug after test if necessary.

      end  % nested function
    end  % function

  end  % methods

  methods (Test)

    function test_noArguments_newFigureWithBothPlots(testcase)
      %%
      % Without arguments, a new figure is created with v(x) above v(t), without warnings.

      fig = verifyWarningFree(testcase, @() mus2.sim.SpeedProfile.plotTimedProfile());

      verifyClass(testcase, fig, "matlab.ui.Figure")
      ax = findobj(fig, Type="axes");
      verifyNumElements(testcase, ax, 2)
      verifyNumElements(testcase, findobj(fig, Tag="RefinedProfile"), 2)

    end  % function

    function test_positionPlot_data(testcase)
      %%
      % v(x) in given axes: the line is the refined profile of getTimedProfile, the markers are
      % the specified points, and there is one zone boundary at x = 4.
      x = [0 1 3 4 5 7 8];
      vx = [0 2 2 0 3 3 0];
      ax = axes(figure);

      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Position", ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1/4, StopDuration=2);

      expected = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1/4, StopDuration=2);
      refined_line = findobj(ax, Tag="RefinedProfile");
      specified_marker = findobj(ax, Tag="SpecifiedPoints");
      boundary = findobj(ax, Tag="ZoneBoundary");

      verifyEqual(testcase, refined_line.XData(:), expected.XRefined)
      verifyEqual(testcase, refined_line.YData(:), expected.VRefined)
      % The boundary point x = 4 is the end of zone 1 and the start of zone 2.
      verifyEqual(testcase, specified_marker.XData(:), [0 1 3 4 4 5 7 8]')
      verifyEqual(testcase, specified_marker.YData(:), [0 2 2 0 0 3 3 0]')
      verifyNumElements(testcase, boundary, 1)
      verifyEqual(testcase, boundary.Value, 4)

    end  % function

    function test_timePlot_data(testcase)
      %%
      % v(t) in given axes: the line is the refined profile of getTimedProfile, the markers are
      % at the specified times, and the stop of 2 between the zones is shaded.
      x = [0 1 3 4 5 7 8];
      vx = [0 2 2 0 3 3 0];
      ax = axes(figure);

      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Time", ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1/4, StopDuration=2);

      expected = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1/4, StopDuration=2);
      zone_data = mus2.sim.SpeedProfile.buildZoneData( ...
        HorizontalPosition=x, SpeedProfile=vx, MaxStep=1/4, StopDuration=2);
      refined_line = findobj(ax, Tag="RefinedProfile");
      specified_marker = findobj(ax, Tag="SpecifiedPoints");
      stop_shade = findobj(ax, Tag="Stop");

      verifyEqual(testcase, refined_line.XData(:), expected.TDerived)
      verifyEqual(testcase, refined_line.YData(:), expected.VRefined)
      verifyEqual(testcase, specified_marker.XData(:), ...
        [zone_data(1).Table3.TIdentified; zone_data(2).Table3.TIdentified])
      verifyNumElements(testcase, stop_shade, 1)
      t_end_1 = zone_data(1).Table1.TDerived(end);
      verifyEqual(testcase, stop_shade.Value, [t_end_1, t_end_1 + 2], AbsTol=1e-12)

    end  % function

    function test_timePlot_noStopForBackToBackZones(testcase)
      %%
      % Without StopDuration, the zones are back to back, so there is no stop to shade.
      ax = axes(figure);

      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Time");

      verifyEmpty(testcase, findobj(ax, Tag="Stop"))
      verifyNumElements(testcase, ax.Legend.String, 2)

    end  % function

    function test_legendBelowAxes(testcase)
      %%
      % The legends are below the axes in one row, so that they never hide the curves.
      ax_position = axes(figure);
      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax_position, Plot="Position", StopDuration=1);
      verifyEqual(testcase, string(ax_position.Legend.Location), "southoutside")
      verifyEqual(testcase, string(ax_position.Legend.Orientation), "horizontal")

      ax_time = axes(figure);
      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax_time, Plot="Time", StopDuration=1);
      verifyEqual(testcase, string(ax_time.Legend.Location), "southoutside")
      verifyEqual(testcase, string(ax_time.Legend.Orientation), "horizontal")

    end  % function

    function test_zoneData_sameAsDirect(testcase)
      %%
      % DataSource="zonedata" with the output of buildZoneData gives the same plot as computing
      % it from the same options.
      options = {"HorizontalPosition", [0 1 3 4 5 7 8], "SpeedProfile", [0 2 2 0 3 3 0], ...
        "MaxStep", 1/4, "ZoneTiming", "ZoneStartTime", "ZoneStartTime", [0 5]};
      zone_data = mus2.sim.SpeedProfile.buildZoneData(options{:});

      plot_types = ["Position" "Time"];
      axes_direct = [axes(figure), axes(figure)];
      axes_zone_data = [axes(figure), axes(figure)];

      for plot_k = 1 : numel(plot_types)
        ax_direct = axes_direct(plot_k);
        mus2.sim.SpeedProfile.plotTimedProfile(options{:}, ParentAxes=ax_direct, Plot=plot_types(plot_k));
        ax_zone_data = axes_zone_data(plot_k);
        mus2.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata", ZoneData=zone_data, ...
          ParentAxes=ax_zone_data, Plot=plot_types(plot_k));

        for tag = ["RefinedProfile" "SpecifiedPoints"]
          direct = findobj(ax_direct, Tag=tag);
          from_zone_data = findobj(ax_zone_data, Tag=tag);
          verifyEqual(testcase, from_zone_data.XData, direct.XData)
          verifyEqual(testcase, from_zone_data.YData, direct.YData)
        end  % for
      end  % for

    end  % function

    function test_singlePlotInNewFigure(testcase)
      %%
      % Plot="Time" without ParentAxes creates a new figure with one axes.

      fig = mus2.sim.SpeedProfile.plotTimedProfile(Plot="Time");

      verifyNumElements(testcase, findobj(fig, Type="axes"), 1)

    end  % function

    function test_returnsFigureOfParentAxes(testcase)
      %%
      % The returned figure is the figure of ParentAxes, also if the axes are in a layout.
      fig = uifigure;
      grid_layout = uigridlayout(fig, [1 1]);
      ax = uiaxes(grid_layout);

      returned = mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Position");

      verifySameHandle(testcase, returned, fig)

    end  % function

    function test_theme(testcase)
      %%
      % Theme and ThemeMode are applied to the new figure.

      fig = mus2.sim.SpeedProfile.plotTimedProfile(Theme="dark", ThemeMode="manual");

      verifyEqual(testcase, string(fig.Theme.BaseColorStyle), "dark")
      verifyEqual(testcase, string(fig.ThemeMode), "manual")

    end  % function

    function test_replotClearsAxes(testcase)
      %%
      % Plotting again into the same axes replaces the previous plot.
      ax = axes(figure);

      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Time", StopDuration=2);
      mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax, Plot="Time");

      verifyNumElements(testcase, findobj(ax, Tag="RefinedProfile"), 1)
      verifyEmpty(testcase, findobj(ax, Tag="Stop"))

    end  % function

    function errorcase_parentAxesWithBothPlots(testcase)
      %%
      % ParentAxes is one axes, so it cannot hold both plots.
      ax = axes(figure);

      verifyError(testcase, @() mus2.sim.SpeedProfile.plotTimedProfile(ParentAxes=ax), ...
        "plotTimedProfile:ParentAxesNeedsSinglePlot")

    end  % function

    function errorcase_missingZoneData(testcase)
      %%
      % DataSource="zonedata" needs ZoneData.

      verifyError(testcase, @() mus2.sim.SpeedProfile.plotTimedProfile(DataSource="zonedata"), ...
        "plotTimedProfile:MissingZoneData")

    end  % function

  end  % methods
end  % classdef
