classdef uiTest_RoadGradeProfile_SpeedProfile < matlab.uitest.TestCase
  % Class-based unit test for app
  %
  % The Speed Profile App's "Get" and "Set" buttons on the BEV demo model: the app writes the
  % same speed reference as the validation scripts. The model is changed in memory only and
  % never saved (bdclose all in the teardown).

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html

  % Copyright 2026 The MathWorks, Inc.

  properties (Constant)
    ModelName = "DemoModel_BEV_RoadGradeProfile_SpeedRefLUT"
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
    % Functions in the Test section are the tests.
    % Before a function in this section runs, the functions defined in the TestMethodSetup section run.

    function uitest_getAndSetToSpeedReference(testcase)
      %%
      % "Get" loads the parameters of scenario 1, and "Set" writes the profile to the speed
      % reference block: the same numbers as getTimedProfile, as text with 15 significant digits.
      % The units of the block are not changed.
      evalin("base", "setParams_RoadGradeProfile_SpeedProfile_1")
      params = evalin("base", "SpeedParams");
      block = testcase.ModelName + "/Speed Reference";
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(BlockPath=block);

      type(testcase, app.StructParameterUI.StructNameDropDownUI.MainDropDown, "SpeedParams")
      press(testcase, app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton)
      verifyEqual(testcase, app.StatusUI.ValueString, ["Loaded from SpeedParams."; "OK"])

      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)  % !test-target
      verifyEqual(testcase, app.StatusUI.ValueString(1), "Set to the block: " + block)

      expected = mus2.sim.SpeedProfile.getTimedProfile( ...
        HorizontalPosition=params.HorizontalPosition, SpeedProfile=params.SpeedProfile, ...
        ZeroSpeedThreshold=params.ZeroSpeedThreshold, MaxStep=params.MaxStep, ...
        ZoneTiming=params.ZoneTiming, StopDuration=params.StopDuration);
      verifyEqual(testcase, string(get_param(block, "x")), "[" + join(compose("%.15g", expected.TDerived'), " ") + "]")
      verifyEqual(testcase, string(get_param(block, "f")), "[" + join(compose("%.15g", expected.VRefined'), " ") + "]")
      verifyEqual(testcase, string(get_param(block, "interp_method")), "simscape.enum.interpolation.smooth")
      verifyEqual(testcase, string(get_param(block, "extrap_method")), "simscape.enum.extrapolation.nearest")
      verifyEqual(testcase, string(get_param(block, "x_unit")), "s")
      verifyEqual(testcase, string(get_param(block, "f_unit")), "km/hr")

    end  % function

    function uitest_simulateAfterSet(testcase)
      %%
      % After "Set", the model drives the profile of the app once the block unit matches the
      % numbers (m/s): the vehicle ends at rest at the end of the road.
      evalin("base", "setParams_RoadGradeProfile_SpeedProfile_1")
      road = evalin("base", "Road");
      block = testcase.ModelName + "/Speed Reference";
      app = mus2.sim.SpeedProfile.SpeedProfileAppMain(BlockPath=block);
      type(testcase, app.StructParameterUI.StructNameDropDownUI.MainDropDown, "SpeedParams")
      press(testcase, app.StructParameterUI.GetParametersFromBaseWorkspaceUI.MainButton)
      press(testcase, app.SelectorUI.SetParametersToBlockUI.MainButton)  % !test-target
      end_time = app.TotalTimeUI.MainDoubleValue;

      sim_in = Simulink.SimulationInput(testcase.ModelName);
      sim_in = setBlockParameter(sim_in, block, f_unit = "m/s");
      road_block = testcase.ModelName + "/Road Grade Profile";
      sim_in = setBlockParameter(sim_in, road_block, x_vector = mat2str(road.HorizontalPosition));
      sim_in = setBlockParameter(sim_in, road_block, x_vector_unit = "m");
      sim_in = setBlockParameter(sim_in, road_block, grade_vector = mat2str(road.GradePercent));
      sim_in = setModelParameter(sim_in, StopTime = string(ceil(end_time) + 100));
      sim_out = verifyWarningFree(testcase, @() sim(sim_in));

      speed = sim_out.logsout.get("Vehicle speed").Values;
      t = speed.Time;
      V = value(simscape.Value(speed.Data, speed.DataInfo.Units.Name), "m/s");
      road_length = road.HorizontalPosition(end) - road.HorizontalPosition(1);
      % With the model's default RelTol (1e-3), the distance is 1.67 m (4.0e-5) more than the road.
      verifyEqual(testcase, trapz(t, V), road_length, RelTol=1e-4)
      verifyLessThanOrEqual(testcase, abs(V(end)), 0.01)

    end  % function

  end  % methods
end  % classdef
