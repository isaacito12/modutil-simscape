classdef unittest_ElevationProfile_buildProfileTableFromBlock < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % A temporary model, built in memory and never saved.
    ModelName = "ut_buildProfileTableFromBlock"
    BlockPath string

    % A profile with no plateaus, so that "linear" and "smooth" differ.
    XVec = [0 50 100 200]
    GradeVec = [0 4 -1 2]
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
      set_param(testcase.BlockPath, ...
        "x_vector", mat2str(testcase.XVec), ...
        "grade_vector", mat2str(testcase.GradeVec), ...
        "left_elevation", "5")
    end  % function

  end  % methods

  methods (Test)

    function test_interpMethod_dialogForms(testcase)
      %%
      % The dialog value is an expression: the enumeration member or its integer value.
      dialog_values = [
        "simscape.enum.interpolation.linear"
        "1"
        "simscape.enum.interpolation.smooth"
        "2"
        ];
      expected_methods = [
        simscape.enum.interpolation.linear
        simscape.enum.interpolation.linear
        simscape.enum.interpolation.smooth
        simscape.enum.interpolation.smooth
        ];
      for k = 1:numel(dialog_values)
        set_param(testcase.BlockPath, "profile_interp_method", dialog_values(k))
        result = mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath);
        verifyProfileTable(testcase, result, expected_methods(k))
      end  % for
    end  % function

    function test_interpMethod_baseWorkspaceVariable(testcase)
      %%
      % The dialog value can refer to a base workspace variable.
      var_name = "ut_buildProfileTableFromBlock_method";
      assignin("base", var_name, simscape.enum.interpolation.smooth)
      addTeardown(testcase, @() evalin("base", "clear " + var_name))

      set_param(testcase.BlockPath, "profile_interp_method", var_name)
      result = mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath);
      verifyProfileTable(testcase, result, simscape.enum.interpolation.smooth)
    end  % function

    function test_interpolationInterval(testcase)
      %%
      % InterpolationInterval sets the maximum spacing of the refined points.
      result = mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath, ...
        InterpolationInterval = simscape.Value(0.01, "km"));
      x = value(result.HorizontalDistance, "m");
      verifyEqual(testcase, x([1 end]), [0; 200])
      verifyLessThanOrEqual(testcase, max(diff(x)), 10 + 1e-9)
      verifyEqual(testcase, result.Properties.CustomProperties.InterpolationInterval, 10)
    end  % function

    function test_blockUnits(testcase)
      %%
      % The columns use the units of the block parameters.
      set_param(testcase.BlockPath, ...
        "x_vector", mat2str(testcase.XVec / 1000), "x_vector_unit", "km", ...
        "left_elevation", "500", "left_elevation_unit", "cm")
      result = mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath);
      verifyEqual(testcase, string(unit(result.HorizontalDistance)), "km")
      verifyEqual(testcase, string(unit(result.Elevation)), "cm")

      % The same profile as with the default units (m), so the same values in m.
      verifyProfileTable(testcase, result, simscape.enum.interpolation.smooth)
    end  % function

    function test_initialPositionNotEvaluated(testcase)
      %%
      % The table does not depend on the initial position, so it is not evaluated: a value
      % that the base workspace cannot evaluate (e.g. a model workspace variable) is fine.
      set_param(testcase.BlockPath, "initial_position", "ut_undefined_initial_position")
      result = mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath);
      verifyProfileTable(testcase, result, simscape.enum.interpolation.smooth)
      verifyFalse(testcase, any(startsWith(fieldnames(result.Properties.CustomProperties), "InitialHorizontalPosition")))
    end  % function

    function errorcase_notStrictlyAscending(testcase)
      %%
      % rawbuildElevationProfile checks the horizontal positions.
      set_param(testcase.BlockPath, "x_vector", "[0 100 50 200]")
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath), ...
        "mustBeStrictAscend:InvalidData")
    end  % function

    function errorcase_emptyBlockPath(testcase)
      %%
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.buildProfileTableFromBlock(""), ...
        "buildProfileTableFromBlock:InvalidBlockPath")
    end  % function

    function errorcase_invalidInterpMethod(testcase)
      %%
      % A value that is not a member of simscape.enum.interpolation is an error.
      % Before, any value other than "simscape.enum.interpolation.linear" was taken as smooth.
      set_param(testcase.BlockPath, "profile_interp_method", "3")
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.buildProfileTableFromBlock(testcase.BlockPath), ...
        "MATLAB:class:InvalidEnum")
    end  % function

  end  % methods

  methods (Access = private)

    function verifyProfileTable(testcase, result, expected_method)
      % The table follows the interpolation method of the block.
      verifyEqual(testcase, result.Properties.CustomProperties.InterpolationMethod, expected_method)

      if expected_method == simscape.enum.interpolation.smooth
        interp_name = "makima";
      else
        interp_name = "linear";
      end  % if
      x = value(result.HorizontalDistance, "m");
      verifyEqual(testcase, result.GradePercent, interp1(testcase.XVec, testcase.GradeVec, x, interp_name), ...
        AbsTol=1e-12)
      verifyEqual(testcase, value(result.Elevation, "m"), ...
        mus2.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, expected_method, 5, x), ...
        AbsTol=1e-9)
    end  % function

  end  % methods
end  % classdef
