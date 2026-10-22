classdef unittest_ElevationProfile_rawfindInitialElevation < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    Linear = int32(simscape.enum.interpolation.linear)
    Smooth = int32(simscape.enum.interpolation.smooth)
  end  % properties

  methods (Test)

    function test_insideProfile(testcase)
      %%
      % 10 % everywhere, left elevation 0: z0 = 0.1*x0.
      for inipos = [0 50 99.95 100]
        z0 = mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100], [10 10 10], testcase.Linear, 0, inipos);
        verifyEqual(testcase, z0, 0.1*inipos, AbsTol=1e-12)
      end  % for
    end  % function

    function test_outsideProfile_nearestGrade(testcase)
      %%
      % Outside the profile the grade is the nearest end value (as in the block), so the
      % elevation continues on a straight line. Before, the last grade was returned as z0.
      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100], [10 10 10], testcase.Linear, 0, 120);
      verifyEqual(testcase, z0, 12, AbsTol=1e-12)

      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100], [10 10 10], testcase.Linear, 0, -10);
      verifyEqual(testcase, z0, -1, AbsTol=1e-12)
    end  % function

    function test_endOfProfile_notMultipleOfStep(testcase)
      %%
      % The profile end 100.05 is not a multiple of the default step 0.1; z0 there is exact.
      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100.05], [10 10 10], testcase.Linear, 0, 100.05);
      verifyEqual(testcase, z0, 10.005, AbsTol=1e-12)
    end  % function

    function test_independentOfStep(testcase)
      %%
      % The step dx is used only for the second output.
      args = {[0 50 100 200], [0 4 -1 2], testcase.Smooth, 5, 137};
      z_a = mus1.sim.ElevationProfile.rawfindInitialElevation(args{:}, 0.1);
      z_b = mus1.sim.ElevationProfile.rawfindInitialElevation(args{:}, 25);
      verifyEqual(testcase, z_a, z_b)
    end  % function

    function test_sameAsIntegral(testcase)
      %%
      % z0 is the integral of the grade (rawintegrateGrade) for both methods.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      for method = ["linear", "smooth"]
        method_enum = int32(simscape.enum.interpolation.(method));
        z0 = mus1.sim.ElevationProfile.rawfindInitialElevation(x_vec, grade, method_enum, 5, 137);
        verifyEqual(testcase, z0, mus1.sim.ElevationProfile.rawintegrateGrade(x_vec, grade, method, 5, 137))
      end  % for
    end  % function

    function test_secondOutput_profileTable(testcase)
      %%
      % The second output is the refined profile, which passes through z0.
      [z0, profile_data] = mus1.sim.ElevationProfile.rawfindInitialElevation( ...
        [0 50 100], [0 10 10], testcase.Linear, 1, 50, 5);
      verifyEqual(testcase, profile_data.x(end), 100, AbsTol=1e-12)
      verifyEqual(testcase, interp1(profile_data.x, profile_data.z, 50), z0, AbsTol=1e-12)
    end  % function

    function test_handComputed(testcase)
      %%
      % Defaults: -1 % from x = -100 with left elevation 1, so z(0) = 1 - 0.01*100 = 0.
      verifyEqual(testcase, mus1.sim.ElevationProfile.rawfindInitialElevation(), 0, AbsTol=1e-12)

      % 2 % from x = 0, so z(50) = 1.
      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100], [2 2 2], testcase.Linear, 0, 50);
      verifyEqual(testcase, z0, 1, AbsTol=1e-12)

      % Smooth transitions between plateaus of 0 % and 1 %: the makima transition from
      % x = 100 to 200 is symmetric, so it adds 0.5 m, and 200 to 250 adds 0.5 m.
      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation( ...
        [0 50 100, 200 250 300, 400 450 500], [0 0 0, 1 1 1, 0 0 0], testcase.Smooth, 3, 250);
      verifyEqual(testcase, z0, 4, AbsTol=1e-12)
    end  % function

    function test_secondOutput_defaultStep(testcase)
      %%
      % Without dx, the refined profile uses the default of rawbuildElevationProfile
      % (1/100 of the range, 101 points), also for a long profile. Before, the default
      % was 0.1 (100,001 points for 10 km).
      for x_vec = {[0 50 100], [0 5000 10000]}
        [~, profile_data] = mus1.sim.ElevationProfile.rawfindInitialElevation( ...
          x_vec{1}, [0 10 10], testcase.Smooth, 1, 50);
        verifyEqual(testcase, height(profile_data), 101)
        verifyEqual(testcase, profile_data, ...
          mus1.sim.ElevationProfile.rawbuildElevationProfile(x_vec{1}, [0 10 10], testcase.Smooth, 1))
      end  % for
    end  % function

    function test_invalidStep_onlyForSecondOutput(testcase)
      %%
      % dx is used only for the second output, so it is checked only then.
      args = {[0 50 100], [0 10 10], testcase.Linear, 1, 50, 0};
      z0 = mus1.sim.ElevationProfile.rawfindInitialElevation(args{:});
      verifyEqual(testcase, z0, 1 + 2.5, AbsTol=1e-12)
      verifyError(testcase, @() outputBoth(args), "rawbuildElevationProfile:InvalidInterpolationInterval")

      function outputBoth(args)
        [~, ~] = mus1.sim.ElevationProfile.rawfindInitialElevation(args{:});
      end  % function
    end  % function

    function test_interpMethod_simscapeInt32(testcase)
      %%
      % The Simscape component passes the int32 value of simscape.enum.interpolation,
      % with 5 arguments. It gives the same result as the enumeration and the member name,
      % for both outputs.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      for method = ["linear", "smooth"]
        method_enum = simscape.enum.interpolation.(method);
        [z0_expected, table_expected] = mus1.sim.ElevationProfile.rawfindInitialElevation( ...
          x_vec, grade, method_enum, 5, 137, 5);
        verifyEqual(testcase, ...
          mus1.sim.ElevationProfile.rawfindInitialElevation(x_vec, grade, int32(method_enum), 5, 137), z0_expected)
        for method_form = {int32(method_enum), method}
          [z0, profile_data] = mus1.sim.ElevationProfile.rawfindInitialElevation( ...
            x_vec, grade, method_form{1}, 5, 137, 5);
          verifyEqual(testcase, z0, z0_expected)
          verifyEqual(testcase, profile_data, table_expected)
        end  % for
      end  % for
    end  % function

    function test_interpMethod_methodsDiffer(testcase)
      %%
      % The method is used: linear and smooth give different z0 on a profile without plateaus.
      x_vec = [0 50 100 200]; grade = [0 4 -1 2];
      z0_linear = mus1.sim.ElevationProfile.rawfindInitialElevation(x_vec, grade, testcase.Linear, 0, 137);
      z0_smooth = mus1.sim.ElevationProfile.rawfindInitialElevation(x_vec, grade, testcase.Smooth, 0, 137);
      verifyGreaterThan(testcase, abs(z0_smooth - z0_linear), 1e-3)
    end  % function

    function errorcase_invalidInterpMethod(testcase)
      %%
      % Before, any value other than 1 was taken as smooth.
      for method_form = {int32(0), int32(3), "cubic"}
        verifyError(testcase, ...
          @() mus1.sim.ElevationProfile.rawfindInitialElevation([0 50 100], [0 0 0], method_form{1}, 0, 50), ...
          "MATLAB:validation:UnableToConvert")
      end  % for
    end  % function

  end  % methods
end  % classdef
