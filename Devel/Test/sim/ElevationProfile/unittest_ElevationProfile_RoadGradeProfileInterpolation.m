classdef unittest_ElevationProfile_RoadGradeProfileInterpolation < matlab.unittest.TestCase
  % Class-based unit test
  %
  % Regression test: the MATLAB functions of mus1.sim.ElevationProfile reproduce the grade
  % interpolation of the Road Grade Profile block (tablelookup in RoadGradeProfile.ssc):
  % "smooth" is makima, "linear" is linear, and outside the profile the grade is the
  % nearest end value. rawintegrateGrade relies on it for the initial elevation and the
  % refined profile.

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % A temporary model, built in memory and never saved.
    ModelName = "ut_RoadGradeProfileInterpolation"

    % A profile with no plateaus and uneven spacing, so that makima, pchip, spline,
    % and linear differ clearly.
    XVec = [0 30 50 120 135 200 260 400]
    GradeVec = [1 4 -2 3 6 -1 2 0.5]

    % The vehicle starts before the profile and passes its end (speed 1 m/s).
    InitialPosition = -20
    StopTime = 440
  end  % properties

  methods (TestClassSetup)

    function useTemporaryFolder(testcase)
      %%
      % Simulation artifacts, if any, go to a temporary folder.
      applyFixture(testcase, matlab.unittest.fixtures.WorkingFolderFixture)
    end  % function

  end  % methods

  methods (TestMethodSetup)

    function createModel(testcase)
      %%
      % Constant curvilinear speed into the Road Grade Profile block; the outputs end in
      % PS-Simulink converters and terminators.
      mdl = testcase.ModelName;
      if bdIsLoaded(mdl)
        close_system(mdl, 0)
      end  % if
      new_system(mdl)
      addTeardown(testcase, @() close_system(mdl, 0))

      add_block("nesl_utility/Solver Configuration", mdl + "/Solver")
      add_block("fl_lib/Physical Signals/Sources/PS Constant", mdl + "/Speed")
      set_param(mdl + "/Speed", "constant", "1", "constant_unit", "m/s")

      blk = mdl + "/Road Grade Profile";
      add_block("nesl_utility/Simscape Component", blk)
      set_param(blk, "SourceFile", "RoadGradeProfile")
      set_param(blk, ...
        "x_vector", mat2str(testcase.XVec), ...
        "grade_vector", mat2str(testcase.GradeVec), ...
        "initial_position", num2str(testcase.InitialPosition))

      speed_ports = get_param(mdl + "/Speed", "PortHandles");
      block_ports = get_param(blk, "PortHandles");
      solver_ports = get_param(mdl + "/Solver", "PortHandles");
      add_line(mdl, speed_ports.RConn(1), block_ports.LConn(1))
      add_line(mdl, solver_ports.RConn(1), block_ports.LConn(1))

      for k = 1:numel(block_ports.RConn)
        converter = mdl + "/Converter" + k;
        terminator = mdl + "/Terminator" + k;
        add_block("nesl_utility/PS-Simulink Converter", converter)
        add_block("simulink/Sinks/Terminator", terminator)
        converter_ports = get_param(converter, "PortHandles");
        terminator_ports = get_param(terminator, "PortHandles");
        add_line(mdl, block_ports.RConn(k), converter_ports.LConn(1))
        add_line(mdl, converter_ports.Outport(1), terminator_ports.Inport(1))
      end  % for

      % Tight tolerances for the elevation check. With MaxStep 1, the solver warns about
      % the minimum step size where the linear grade crosses zero (x = 43.3 m).
      set_param(mdl, ...
        "StopTime", num2str(testcase.StopTime), ...
        "SimscapeLogType", "all", "SimscapeLogName", "simlog", ...
        "MaxStep", "0.5", "RelTol", "1e-8", "AbsTol", "1e-10")
    end  % function

  end  % methods

  methods (Test)

    function test_smooth_isMakima(testcase)
      %%
      [x, grade] = simulateGrade(testcase, "smooth");
      inside = isInside(testcase, x);
      verifyEqual(testcase, grade(inside), interp1(testcase.XVec, testcase.GradeVec, x(inside), "makima"), ...
        AbsTol=1e-9)

      % The profile tells makima from pchip (0.77 % apart), so the check is meaningful.
      verifyGreaterThan(testcase, ...
        max(abs(grade(inside) - interp1(testcase.XVec, testcase.GradeVec, x(inside), "pchip"))), 0.1)
    end  % function

    function test_linear_isLinear(testcase)
      %%
      [x, grade] = simulateGrade(testcase, "linear");
      inside = isInside(testcase, x);
      verifyEqual(testcase, grade(inside), interp1(testcase.XVec, testcase.GradeVec, x(inside), "linear"), ...
        AbsTol=1e-6)
    end  % function

    function test_outside_nearestGrade(testcase)
      %%
      for method = ["smooth", "linear"]
        [x, grade] = simulateGrade(testcase, method);
        verifyNotEmpty(testcase, grade(x < testcase.XVec(1)))
        verifyNotEmpty(testcase, grade(x > testcase.XVec(end)))
        verifyEqual(testcase, unique(grade(x < testcase.XVec(1))), testcase.GradeVec(1))
        verifyEqual(testcase, unique(grade(x > testcase.XVec(end))), testcase.GradeVec(end))
      end  % for
    end  % function

    function test_elevation_isIntegralOfGrade(testcase)
      %%
      % The block's elevation (integrated by the solver, starting from rawfindInitialElevation)
      % agrees with rawintegrateGrade, also outside the profile.
      for method = ["smooth", "linear"]
        [x, ~, z] = simulateGrade(testcase, method);
        verifyEqual(testcase, z, ...
          mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method, 0, x), ...
          AbsTol=1e-4)
      end  % for
    end  % function

  end  % methods

  methods (Access = private)

    function [x, grade, z] = simulateGrade(testcase, method)
      % Simulate with the interpolation method; return the logged position, grade, and elevation.
      set_param(testcase.ModelName + "/Road Grade Profile", ...
        "profile_interp_method", "simscape.enum.interpolation." + method)
      out = sim(testcase.ModelName);
      node = out.simlog.Road_Grade_Profile;
      x = node.x.series.values("m");
      grade = node.grade_pct_x.series.values;
      z = node.z.series.values("m");
    end  % function

    function inside = isInside(testcase, x)
      inside = x >= testcase.XVec(1) & x <= testcase.XVec(end);
    end  % function

  end  % methods
end  % classdef
