classdef unittest_ElevationProfile_rawbuildElevationProfile < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function test_gridIncludesEnd(testcase)
      %%
      % 0..100.05 with dx 0.1: the last point is the profile end, and the spacing is at most dx.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100.05], [10 10 10], "linear", 0, 0.1);
      verifyEqual(testcase, result.x(1), 0)
      verifyEqual(testcase, result.x(end), 100.05)
      verifyLessThanOrEqual(testcase, max(diff(result.x)), 0.1)
      verifyEqual(testcase, result.z(end), 10.005, AbsTol=1e-12)
    end  % function

    function test_gridExactMultiple(testcase)
      %%
      % 0..100 with dx 1: 101 points, no extra point from round-off.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [0 0 0], "linear", 0, 1);
      verifyEqual(testcase, height(result), 101)
      verifyEqual(testcase, result.x(end), 100)
    end  % function

    function test_stepLargerThanRange(testcase)
      %%
      % dx larger than the range: both ends only.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 1 2], [10 10 10], "linear", 0, 5);
      verifyEqual(testcase, result.x, [0; 2])
      verifyEqual(testcase, result.z, [0; 0.2], AbsTol=1e-12)
    end  % function

    function test_defaultStep(testcase)
      %%
      % dx = nan (default): 1/100 of the range, so 101 points.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [0 0 0], "linear", 0);
      verifyEqual(testcase, height(result), 101)
    end  % function

    function test_elevationExact_coarseStep(testcase)
      %%
      % Grade [0 10 10] % at [0 50 100], linear: z(100) = 7.5, also with a coarse step.
      % Before, the right Riemann sum gave 8 with dx = 10.
      for dx = [10 1 0.1]
        result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [0 10 10], "linear", 0, dx);
        verifyEqual(testcase, result.z(end), 7.5, AbsTol=1e-12)
      end  % for
    end  % function

    function test_elevationIndependentOfStep(testcase)
      %%
      % The elevation at a common point does not depend on dx.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      coarse = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, "smooth", 5, 50);
      fine = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, "smooth", 5, 0.5);
      verifyEqual(testcase, coarse.z, interp1(fine.x, fine.z, coarse.x), AbsTol=1e-12)
    end  % function

    function test_gradeColumn(testcase)
      %%
      % The grade column is the interpolated grade at the refined points.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, "smooth", 0, 7);
      verifyEqual(testcase, result.grade, interp1(x_vec, grade, result.x, "makima"), AbsTol=1e-12)
    end  % function

    function test_handComputed_defaults(testcase)
      %%
      % Defaults: -1 % from x = -100 to 100 with left elevation 1, so z(100) = 1 - 0.01*200 = -1.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile();
      verifyEqual(testcase, height(result), 101)
      verifyEqual(testcase, result.x(end), 100, AbsTol=1e-12)
      verifyEqual(testcase, result.z(end), -1, AbsTol=1e-12)
      verifyEqual(testcase, result.grade(end), -1, AbsTol=1e-12)
    end  % function

    function test_handComputed_constantGrade(testcase)
      %%
      % Constant grade: a straight line from the left elevation.
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [1 1 1], "linear", 1, 2);
      verifyEqual(testcase, height(result), 51)
      verifyEqual(testcase, result.z(end), 1 + 0.01*100, AbsTol=1e-12)

      result = mus2.sim.ElevationProfile.rawbuildElevationProfile([-100 0 100], -1.5*[1 1 1], "linear", 1.5, 10);
      verifyEqual(testcase, height(result), 21)
      verifyEqual(testcase, result.z(end), 1.5 - 0.015*200, AbsTol=1e-12)
    end  % function

    function test_handComputed_rampsAndPlateaus(testcase)
      %%
      % Linear ramps between plateaus of 10 % and -5 %:
      % up 0.05*10 + 0.1*20 + 0.05*10 = 3 m, down 0.025*10 + 0.05*20 + 0.025*10 = 1.5 m.
      x_vec = [0 10 20, 30 40 50, 60 70 80, 90 100 110, 120 130 140];
      grade = [0 0 0, 10 10 10, 0 0 0, -5 -5 -5, 0 0 0];
      result = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, "linear", 0, 0.2);
      verifyEqual(testcase, height(result), 701)
      verifyEqual(testcase, result.x(end), 140, AbsTol=1e-12)
      verifyEqual(testcase, result.z(end), 1.5, AbsTol=1e-12)
      verifyEqual(testcase, result.grade(end), 0, AbsTol=1e-12)
    end  % function

    function test_interpMethod_acceptedForms(testcase)
      %%
      % The method is simscape.enum.interpolation; its int32 value and its member name
      % convert to it and give the same table. The grade column follows the method.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      for method = ["linear", "smooth"]
        method_enum = simscape.enum.interpolation.(method);
        expected = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, method_enum, 5, 7);
        for method_form = {int32(method_enum), method}
          result = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, method_form{1}, 5, 7);
          verifyEqual(testcase, result, expected)
        end  % for
        if method == "smooth"
          interp_name = "makima";
        else
          interp_name = "linear";
        end  % if
        verifyEqual(testcase, expected.grade, interp1(x_vec, grade, expected.x, interp_name), AbsTol=1e-12)
        verifyEqual(testcase, expected.z, ...
          mus2.sim.ElevationProfile.rawintegrateGrade(x_vec, grade, method_enum, 5, expected.x), AbsTol=1e-12)
      end  % for
    end  % function

    function test_interpMethod_default(testcase)
      %%
      % The default method is linear.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      result_default = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade);
      result_linear = mus2.sim.ElevationProfile.rawbuildElevationProfile(x_vec, grade, ...
        simscape.enum.interpolation.linear);
      verifyEqual(testcase, result_default, result_linear)
    end  % function

    function errorcase_invalidInterpMethod(testcase)
      %%
      for method_form = {int32(3), "cubic"}
        verifyError(testcase, ...
          @() mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [0 0 0], method_form{1}, 0, 1), ...
          "MATLAB:validation:UnableToConvert")
      end  % for
    end  % function

    function errorcase_tooFewPoints(testcase)
      %%
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.rawbuildElevationProfile([0 1], [0 0], "linear", 0, 0.1), ...
        "rawbuildElevationProfile:InvalidHorizontalDistance")
    end  % function

    function errorcase_invalidInterpolationInterval(testcase)
      %%
      % dx must be positive and finite, or nan. Before, 0 failed in linspace, and a negative
      % or infinite dx gave a table without the profile ends.
      for dx = [0 -1 inf -inf]
        verifyError(testcase, ...
          @() mus2.sim.ElevationProfile.rawbuildElevationProfile([0 50 100], [0 0 0], "linear", 0, dx), ...
          "rawbuildElevationProfile:InvalidInterpolationInterval")
      end  % for
    end  % function

    function errorcase_tooFewGradePoints(testcase)
      %%
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.rawbuildElevationProfile([0 1 2], [0 0], "linear", 0, 0.1), ...
        "rawbuildElevationProfile:InvalidRoadGradePercent")
    end  % function

    function errorcase_lengthMismatch(testcase)
      %%
      verifyError(testcase, ...
        @() mus2.sim.ElevationProfile.rawbuildElevationProfile([0 1 2], [0 0 0 0], "linear", 0, 0.1), ...
        "rawbuildElevationProfile:VectorLengthMismatch")
    end  % function

  end  % methods
end  % classdef
