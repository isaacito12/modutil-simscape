classdef unittest_ElevationProfile_plotRoadGradeProfileBlock < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % A temporary model, built in memory and never saved.
    ModelName = "ut_plotRoadGradeProfileBlock"
    BlockPath string
  end  % properties

  methods (TestMethodSetup)

    function createModel(testcase)
      %%
      % A Road Grade Profile block (Simscape Component with RoadGradeProfile.ssc) in a new model.
      if bdIsLoaded(testcase.ModelName)
        close_system(testcase.ModelName, 0)
      end  % if
      new_system(testcase.ModelName)
      addTeardown(testcase, @() close_system(testcase.ModelName, 0))

      testcase.BlockPath = testcase.ModelName + "/Road Grade Profile";
      add_block("nesl_utility/Simscape Component", testcase.BlockPath)
      set_param(testcase.BlockPath, "SourceFile", "RoadGradeProfile")
      set_param(testcase.BlockPath, "x_vector", "[0 50 100 200]", "grade_vector", "[0 4 -1 2]")
    end  % function

    function closeNewFigures(testcase)
      %%
      % Close the figures created by each test.
      figures_before = findall(groot, Type="figure");
      addTeardown(testcase, @() delete(setdiff(findall(groot, Type="figure"), figures_before)))
    end  % function

  end  % methods

  methods (Test)

    function test_figure(testcase)
      %%
      % A figure with the elevation and road grade plots, titled with the block path.
      fig = mus2.sim.ElevationProfile.plotRoadGradeProfileBlock(testcase.BlockPath);
      verifyClass(testcase, fig, "matlab.ui.Figure")
      verifyNumElements(testcase, findobj(fig, Type="axes"), 2)
      verifyNumElements(testcase, findobj(fig, Type="scatter"), 1)
      t_layout = findobj(fig, Type="tiledlayout");
      verifyEqual(testcase, string(t_layout.Title.String), "ut_plotRoadGradeProfileBlock > Road Grade Profile")
    end  % function

    function test_noBaseData(testcase)
      %%
      fig = mus2.sim.ElevationProfile.plotRoadGradeProfileBlock(testcase.BlockPath, PlotBaseData=false);
      verifyEmpty(testcase, findobj(fig, Type="scatter"))
    end  % function

    function errorcase_emptyBlockPath(testcase)
      %%
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.plotRoadGradeProfileBlock(""), ...
        "plotRoadGradeProfileBlock:InvalidBlockPath")
    end  % function

  end  % methods
end  % classdef
