classdef unittest_RoadGradeProfile_SpeedProfile < matlab.unittest.TestCase
  % Class-based unit test
  %
  % The speed profile of the Speed Profile App is the speed reference of the BEV demo model,
  % which drives on the road of the Road Grade Profile block. The parameters are passed to the
  % model with Simulink.SimulationInput by the validation scripts; the model file is not changed.

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2026 The MathWorks, Inc.

  properties (Constant)
    ModelName = "DemoModel_BEV_RoadGradeProfile_SpeedRefLUT"

    % Tolerances, with margin over the values measured in R2026b (in parentheses).

    % Speed tracking, max |V - V_ref| (0.0037 m/s in all scenarios).
    SpeedTrackingTol = 0.01  % m/s

    % Horizontal position and elevation against the exact values, with RelTol = 1e-6 in the
    % validation scripts (scenarios 1 and 2: 6e-4 m and 2e-4 m; scenario 3: 0.0028 m and 0.0017 m).
    PositionTol = 0.01  % m
    ElevationTol = 0.01  % m

    % At the app's points, the integral of the speed reference (the lookup table's makima
    % interpolation of the app's v(t)) against the app's position x(t) (0.0044 m in scenarios 1
    % and 2, 0.0131 m in scenario 3). Before the cap points were equally spaced in time, it was
    % 7.15 m at the end of scenario 1, because near rest the points were far apart in time.
    ReferencePositionTol = 0.05  % m

    % At the app's points, the distance along the road against the app's position, relative to
    % the road length (0.25 m to 0.28 m of 42 km, from the speed tracking).
    AppPositionRelTol = 1e-5

    % At rest during a stop (0.0022 m/s; the position changes by 0.044 m).
    RestSpeedTol = 0.01  % m/s
    RestPositionTol = 0.1  % m

    % No roll-back during a stop on a slope: the speed is not below -RollBackSpeedTol
    % (min 1.2e-4 m/s, i.e., always forward).
    RollBackSpeedTol = 1e-3  % m/s
  end  % properties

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
    % Functions in this "Test" section are the tests.
    % Before each function in this section runs, functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    function PassingTest_Script_1(~)
      evalin("base", "setupParams_DemoModel_BEV_RoadGradeProfile_SpeedRefLUT")
    end  % function

    function PassingTest_Script_2(~)
      evalin("base", "setParams_RoadGradeProfile_SpeedProfile_1")
    end  % function

    function PassingTest_Script_3(~)
      evalin("base", "setParams_RoadGradeProfile_SpeedProfile_2")
    end  % function

    function PassingTest_Script_4(~)
      evalin("base", "setParams_RoadGradeProfile_SpeedProfile_3")
    end  % function

    % -------------------------------------------------------------------------

    function PassingTest_Model_1(testcase)
      verifyWarningFree(testcase, @() load_system(testcase.ModelName))
    end  % function

    function PassingTest_Model_2(testcase)
      verifyWarningFree(testcase, @() sim(testcase.ModelName))
    end  % function

    function PassingTest_Model_3(testcase)
      load_system(testcase.ModelName)
      callback_text = get_param(testcase.ModelName + "/Plot grade profile", "ClickFcn");  % !test-target
      eval(callback_text)
      verifyNumElements(testcase, findall(0, Type="Figure"), 1)
    end  % function

    % =========================================================================

    %% Validation

    function Validation_1(testcase)
      %%
      % One zone, from rest at the start of the road to rest at its end.
      target_name = "Validation_RoadGradeProfile_SpeedProfile_1_live";  % !test-target
      runValidationScript(testcase, target_name)

      result = evalin("base", "result");
      timed_profile = evalin("base", "timed_profile");
      verifyCommonResult(testcase, result, timed_profile)

    end  % function

    function Validation_2(testcase)
      %%
      % Two zones, with a stop on flat road.
      target_name = "Validation_RoadGradeProfile_SpeedProfile_2_live";  % !test-target
      runValidationScript(testcase, target_name)

      result = evalin("base", "result");
      timed_profile = evalin("base", "timed_profile");
      verifyCommonResult(testcase, result, timed_profile)

      % One stop, at 21 km, for 60 s.
      verifyStop(testcase, result, timed_profile, 21000);

    end  % function

    function Validation_3(testcase)
      %%
      % Two zones, with a stop on the 2 % upslope. The model has no brakes: during the stop, the
      % speed controller holds the vehicle with the motor torque.
      target_name = "Validation_RoadGradeProfile_SpeedProfile_3_live";  % !test-target
      runValidationScript(testcase, target_name)

      result = evalin("base", "result");
      timed_profile = evalin("base", "timed_profile");
      verifyCommonResult(testcase, result, timed_profile)

      % One stop, at 11 km, for 60 s.
      in_stop = verifyStop(testcase, result, timed_profile, 11000);

      % The road climbs 2 % at the stop.
      grade_pct = evalin("base", "grade_pct");
      verifyEqual(testcase, grade_pct(in_stop), 2*ones(nnz(in_stop), 1), AbsTol=1e-9)

      % No roll-back: the speed does not become negative during the stop (min 1.2e-4 m/s).
      verifyGreaterThanOrEqual(testcase, min(result.("Vehicle speed")(in_stop)), -testcase.RollBackSpeedTol)

    end  % function

  end  % methods

  methods (Access = private)

    function in_stop = verifyStop(testcase, result, timed_profile, stop_position)
      %%
      % One stop of 60 s at stop_position: the vehicle is at rest, at the stop position.
      stop_windows = evalin("base", "stop_windows");
      stop_positions = evalin("base", "stop_positions");
      verifySize(testcase, stop_windows, [1 2])
      verifyEqual(testcase, stop_positions, stop_position)
      verifyEqual(testcase, diff(stop_windows), 60, AbsTol=1e-9)

      t = seconds(result.Time);
      in_stop = (stop_windows(1) <= t) & (t <= stop_windows(2));
      verifyGreaterThan(testcase, nnz(in_stop), 10)
      verifyLessThanOrEqual(testcase, max(abs(result.("Vehicle speed")(in_stop))), testcase.RestSpeedTol)
      x = result.("Horizontal position")(in_stop);
      verifyLessThanOrEqual(testcase, max(x) - min(x), testcase.RestPositionTol)
      road_length = timed_profile.XRefined(end) - timed_profile.XRefined(1);
      verifyEqual(testcase, result.("Distance along road")(in_stop), stop_positions*ones(nnz(in_stop), 1), ...
        AbsTol=testcase.AppPositionRelTol*road_length)

    end  % function

    function runValidationScript(testcase, target_name)
      %%
      target_fullpath = mus1.FileUtil.getFileFullPath(target_name);

      % Make sure that the target file is in the same folder as this test file.
      verifyTrue(testcase, fileparts(target_fullpath) == string(fileparts(mfilename("fullpath"))))

      % Running the target script loads variables in the base workspace. No warning in the
      % script and in the simulation.
      verifyWarningFree(testcase, @() evalin("base", target_name))

      % Check that the expected timetable variable "result" is in the base workspace.
      % variables and matlab.lang.Workspace.baseWorkspace were released in R2025a.
      % https://www.mathworks.com/help/matlab/ref/matlab.lang.workspace.baseworkspace.html
      % https://www.mathworks.com/help/matlab/ref/matlab.lang.workspace.variables.html
      bspace_all = matlab.lang.Workspace.baseWorkspace;
      bspace_result = variables(bspace_all, "result");
      verifyEqual(testcase, bspace_result.Class, "timetable")

    end  % function

    function verifyCommonResult(testcase, result, timed_profile)
      %%
      t = seconds(result.Time);
      end_time = timed_profile.TDerived(end);
      road_length = timed_profile.XRefined(end) - timed_profile.XRefined(1);

      % The simulation runs past the end of the speed profile.
      verifyGreaterThan(testcase, t(end), end_time)

      % Speed tracking
      V = result.("Vehicle speed");
      verifyLessThanOrEqual(testcase, max(abs(V - result.("Vehicle speed reference"))), testcase.SpeedTrackingTol)

      % The vehicle speed is along the road, and x is its horizontal part.
      verifyEqual(testcase, result.("Horizontal position"), result.("Expected horizontal position"), ...
        AbsTol=testcase.PositionTol)

      % The elevation at the simulated position follows the road grade profile.
      verifyEqual(testcase, result.("Elevation"), result.("Expected elevation"), ...
        AbsTol=testcase.ElevationTol)

      % At the app's points: the speed reference integrates to the app's position x(t), and the
      % distance along the road follows it.
      t_app = timed_profile.TDerived;
      reference_distance = cumtrapz(t, result.("Vehicle speed reference"));
      verifyEqual(testcase, interp1(t, reference_distance, t_app), timed_profile.XRefined, ...
        AbsTol=testcase.ReferencePositionTol)
      verifyEqual(testcase, interp1(t, result.("Distance along road"), t_app), timed_profile.XRefined, ...
        AbsTol=testcase.AppPositionRelTol*road_length)

      % At rest after the end of the profile, at the end of the road.
      after_end = (t >= end_time);
      verifyLessThanOrEqual(testcase, max(abs(V(after_end))), testcase.RestSpeedTol)
      verifyEqual(testcase, result.("Distance along road")(end), timed_profile.XRefined(end), ...
        AbsTol=testcase.AppPositionRelTol*road_length)

    end  % function

  end  % methods
end  % classdef
