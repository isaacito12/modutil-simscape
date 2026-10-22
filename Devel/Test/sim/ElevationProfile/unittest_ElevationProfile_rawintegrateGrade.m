classdef unittest_ElevationProfile_rawintegrateGrade < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % A profile with no plateaus, so that "linear" and "smooth" differ.
    XVec = [0 50 100 200 250 300 470 480 900]
    GradeVec = [0 0 3 5 -2 -2 4 0 1]
  end  % properties

  methods (Test)

    function test_constantGrade_straightLine(testcase)
      %%
      % 10 % everywhere: z = left_z + 0.1*x, also outside the profile.
      xq = [-10 0 25 50 99.95 100 120];
      for method = ["linear", "smooth"]
        z = mus1.sim.ElevationProfile.rawintegrateGrade([0 50 100], [10 10 10], method, 3, xq);
        verifyEqual(testcase, z, 3 + 0.1*xq, AbsTol=1e-12)
      end  % for
    end  % function

    function test_linear_matchesFineTrapezoid(testcase)
      %%
      % The exact integral agrees with a very fine trapezoid sum of the interpolant.
      xq = [0 37 100 333.3 899 900];
      z = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, "linear", 2, xq);
      verifyEqual(testcase, z, 2 + fineIntegral(testcase, "linear", xq), AbsTol=1e-9)
    end  % function

    function test_smooth_matchesFineTrapezoid(testcase)
      %%
      % "smooth" is makima, as in the block's tablelookup.
      xq = [0 37 100 333.3 899 900];
      z = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, "smooth", 2, xq);
      verifyEqual(testcase, z, 2 + fineIntegral(testcase, "smooth", xq), AbsTol=1e-9)
    end  % function

    function test_linear_exactTrapezoid(testcase)
      %%
      % For linear grade, the integral is the trapezoid rule on the profile points:
      % [0 10 10] % at [0 50 100]: 50*(0+10)/2/100 + 50*10/100 = 2.5 + 5 = 7.5.
      z = mus1.sim.ElevationProfile.rawintegrateGrade([0 50 100], [0 10 10], "linear", 0, 100);
      verifyEqual(testcase, z, 7.5, AbsTol=1e-12)
    end  % function

    function test_outside_nearestGrade(testcase)
      %%
      % Outside the profile, the grade is the nearest end value, so z is a straight line
      % from the end elevation.
      for method = ["linear", "smooth"]
        z_ends = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method, 2, [0 900]);
        z = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method, 2, [-20 950]);
        % Grade 0 % left of x = 0, and 1 % right of x = 900.
        verifyEqual(testcase, z, [z_ends(1), z_ends(2) + 1/100*50], AbsTol=1e-12)
      end  % for
    end  % function

    function test_shapeOfQuery(testcase)
      %%
      % The result has the shape of the query positions.
      z = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, "linear", 0, [1; 2; 3]);
      verifySize(testcase, z, [3 1])
    end  % function

    function test_interpMethod_acceptedForms(testcase)
      %%
      % The method is simscape.enum.interpolation. Its int32 value (as passed by the
      % Simscape component) and its member name convert to it and give the same result.
      xq = [-20 0 37 333.3 900 950];
      for method = ["linear", "smooth"]
        method_enum = simscape.enum.interpolation.(method);
        expected = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method_enum, 2, xq);
        for method_form = {int32(method_enum), double(method_enum), method, char(method)}
          z = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method_form{1}, 2, xq);
          verifyEqual(testcase, z, expected)
        end  % for
      end  % for
    end  % function

    function test_interpMethod_methodsDiffer(testcase)
      %%
      % The method is not ignored: the profile has no plateaus, so linear and smooth differ.
      xq = 333.3;
      z_linear = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, int32(1), 0, xq);
      z_smooth = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, int32(2), 0, xq);
      verifyEqual(testcase, z_linear, fineIntegral(testcase, "linear", xq), AbsTol=1e-9)
      verifyEqual(testcase, z_smooth, fineIntegral(testcase, "smooth", xq), AbsTol=1e-9)
      verifyGreaterThan(testcase, abs(z_smooth - z_linear), 1e-3)
    end  % function

    function test_interpMethod_default(testcase)
      %%
      % The default method is linear.
      z_default = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec);
      z_linear = mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, ...
        simscape.enum.interpolation.linear);
      verifyEqual(testcase, z_default, z_linear)
    end  % function

    function errorcase_invalidInterpMethod(testcase)
      %%
      % Values that are not a member of simscape.enum.interpolation are errors.
      for method_form = {int32(0), int32(3), 3, "cubic"}
        verifyError(testcase, ...
          @() mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, method_form{1}, 0, 1), ...
          "MATLAB:validation:UnableToConvert")
      end  % for
      verifyError(testcase, ...
        @() mus1.sim.ElevationProfile.rawintegrateGrade(testcase.XVec, testcase.GradeVec, int32([1 2]), 0, 1), ...
        "MATLAB:validation:IncompatibleSize")
    end  % function

  end  % methods

  methods (Access = private)

    function z = fineIntegral(testcase, method, xq)
      % Reference: trapezoid sum of the interpolated grade on a very fine grid.
      if method == "smooth"
        interp_name = "makima";
      else
        interp_name = "linear";
      end  % if
      xf = linspace(testcase.XVec(1), testcase.XVec(end), 2000001);
      zf = cumtrapz(xf, interp1(testcase.XVec, testcase.GradeVec, xf, interp_name) / 100);
      z = interp1(xf, zf, xq);
    end  % function

  end  % methods
end  % classdef
