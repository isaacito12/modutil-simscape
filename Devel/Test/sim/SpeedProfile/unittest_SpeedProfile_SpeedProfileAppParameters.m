classdef unittest_SpeedProfile_SpeedProfileAppParameters < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function test_defaults(testcase)
      %%
      % The defaults are those of the app, so that an object with the defaults gives the
      % app's default result.
      params = mus1.sim.SpeedProfile.SpeedProfileAppParameters;

      verifyEqual(testcase, params.HorizontalPosition, [0 1 3 4 5 7 8])
      verifyEqual(testcase, params.SpeedProfile, [0 2 2 0 3 3 0])
      verifyEqual(testcase, params.ZeroSpeedThreshold, 1e-6)
      verifyEqual(testcase, params.MaxStep, 1/4)
      verifyEqual(testcase, params.ZoneTiming, "StopDuration")
      verifyEqual(testcase, params.StopDuration, 0)
      verifyEqual(testcase, params.ZoneStartTime, [0 5])

    end  % function

    function test_defaultsWorkWithGetTimedProfile(testcase)
      %%
      params = mus1.sim.SpeedProfile.SpeedProfileAppParameters;
      options = {"HorizontalPosition", params.HorizontalPosition, "SpeedProfile", params.SpeedProfile, ...
        "ZeroSpeedThreshold", params.ZeroSpeedThreshold, "MaxStep", params.MaxStep};

      verifyWarningFree(testcase, @() mus1.sim.SpeedProfile.getTimedProfile(options{:}, ...
        ZoneTiming=params.ZoneTiming, StopDuration=params.StopDuration))
      verifyWarningFree(testcase, @() mus1.sim.SpeedProfile.getTimedProfile(options{:}, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=params.ZoneStartTime))

    end  % function

    function test_columnVectorBecomesRow(testcase)
      %%
      params = mus1.sim.SpeedProfile.SpeedProfileAppParameters;
      params.HorizontalPosition = [0; 1; 2];

      verifySize(testcase, params.HorizontalPosition, [1 3])

    end  % function

    function test_sampleParams(testcase)
      %%
      % The sample parameter script creates SpeedParams with valid values.
      sample_file = mus1.FileUtil.getFileFullPath("SpeedProfile_SampleParams1.m");
      run(sample_file)

      verifyClass(testcase, SpeedParams, "mus1.sim.SpeedProfile.SpeedProfileAppParameters")
      verifyEqual(testcase, SpeedParams.ZoneTiming, "ZoneStartTime")
      timed_profile = mus1.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=SpeedParams.HorizontalPosition, SpeedProfile=SpeedParams.SpeedProfile, ...
        ZeroSpeedThreshold=SpeedParams.ZeroSpeedThreshold, MaxStep=SpeedParams.MaxStep, ...
        ZoneTiming="ZoneStartTime", ZoneStartTime=SpeedParams.ZoneStartTime);
      verifyEqual(testcase, timed_profile.TDerived(1), 0)

    end  % function

    function test_invalidValues(testcase)
      %%
      params = mus1.sim.SpeedProfile.SpeedProfileAppParameters;

      verifyError(testcase, @() setValue("ZoneTiming", "Other"), "MATLAB:validators:mustBeMember")
      verifyError(testcase, @() setValue("MaxStep", 0), "MATLAB:validators:mustBePositive")
      verifyError(testcase, @() setValue("MaxStep", [1 2]), "MATLAB:validation:IncompatibleSize")
      verifyError(testcase, @() setValue("ZeroSpeedThreshold", -1), "MATLAB:validators:mustBeNonnegative")
      verifyError(testcase, @() setValue("StopDuration", -1), "MATLAB:validators:mustBeNonnegative")
      verifyError(testcase, @() setValue("HorizontalPosition", [0 Inf]), "MATLAB:validators:mustBeFinite")
      verifyError(testcase, @() setValue("SpeedProfile", [0 1i]), "MATLAB:validators:mustBeReal")

      function setValue(name, value)
        params.(name) = value;
      end  % nested function
    end  % function

  end  % methods
end  % classdef
