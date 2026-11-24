classdef unittest_RotationalFrictionTorque < matlab.unittest.TestCase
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
    % Functions in this "Test" section are the tests.
    % Before each function in this section runs, functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    function PassingTest_1_1(~)
      mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueModelParameters  % !test-target
    end  % function

    function PassingTest_1_2(~)
      mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueModelParameters(Initialization=true)  % !test-target
    end  % function

    function PassingTest_2_1(~)
      mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet  % !test-target
    end  % function

    function PassingTest_2_2(~)
      mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet(Initialization=true)  % !test-target
    end  % function

    function PassingTest_3_1(~)
      RotationalFrictionTorque_SampleParams1  % !test-target
    end  % function

    function PassingTest_3_2(~)
      RotationalFrictionTorque_SampleParams2  % !test-target
    end  % function

    function PassingTest_4_1(~)
      mus2.app.RotationalFrictionTorque.plotRotationalFrictionTorque  % !test-target
    end  % function

    function PassingTest_4_2(~)
      mus2.app.RotationalFrictionTorque.plotRotationalFrictionTorque(DataSource="direct")  % !test-target
    end  % function

    function PassingTest_4_3(~)
      mus2.app.RotationalFrictionTorque.plotRotationalFrictionTorque(DataSource="dataset")  % !test-target
    end  % function

    function PassingTest_4_4(~)
      ds = mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet(Initialization=true);

      ds.PlotAngularVelocityUnit = "rad/s";
      ds.PlotTorqueUnit = "lbf*ft";

      ds.ModelParams.ViscousCoefficient = simscape.Value(0.1, "N*m/(rad/s)");

      mus2.app.RotationalFrictionTorque.plotRotationalFrictionTorque(DataSource="dataset", DataSet=ds)  % !test-target

    end  % function

    function PassingTest_4_5_output_arg(testcase)
      fig = mus2.app.RotationalFrictionTorque.plotRotationalFrictionTorque;
      addTeardown(testcase, @() delete(fig))
      verifyClass(testcase, fig, ?matlab.ui.Figure)
    end  % function

    %% Tests

    function Test_1_1(testcase)
      model_name = "RotationalFrictionTorque_SampleModel_refsub_24b";

      % Make sure the model exists in the MATLAB path.
      target_fullpath = mus2.FileUtil.getFileFullPath(model_name);
      verifyTrue(testcase, isscalar(target_fullpath))
      verifyTrue(testcase, isfile(target_fullpath))

      block_path = model_name + "/Rotational Friction1";

      ds = mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet(BlockPath=block_path);  % !test-target

      verifyEqual(testcase, ds.BlockPath, block_path)
      verifyEqual(testcase, ds.ModelName, model_name)
      verifyEqual(testcase, ds.ModelParams.BreakawayTorque, simscape.Value(50, "N*m"))
      verifyEqual(testcase, ds.ModelParams.BreakawayVelocity, simscape.Value(10, "rpm"))
      verifyEqual(testcase, ds.ModelParams.CoulombTorque, simscape.Value(10, "N*m"))
      verifyEqual(testcase, ds.ModelParams.ViscousCoefficient, simscape.Value(0.3, "N*m/rpm"))

    end  % function

    function Test_1_2(testcase)

      model_name = "RotationalFrictionTorque_SampleModel_refsub_24b";

      % Make sure the model exists in the MATLAB path.
      target_fullpath = mus2.FileUtil.getFileFullPath(model_name);
      verifyTrue(testcase, isscalar(target_fullpath))
      verifyTrue(testcase, isfile(target_fullpath))

      % The target block uses a variable in the base workspace.
      % Load the variables from the script.
      evalin("base", "RotationalFrictionTorque_SampleParams2")

      block_path = model_name + "/Rotational Friction2";

      ds = mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet(BlockPath=block_path);  % !test-target

      verifyEqual(testcase, ds.BlockPath, block_path)
      verifyEqual(testcase, ds.ModelName, model_name)
      verifyEqual(testcase, ds.ModelParams.BreakawayTorque, simscape.Value(400, "lbf*in"))
      verifyEqual(testcase, ds.ModelParams.BreakawayVelocity, simscape.Value(10, "rpm"))
      verifyEqual(testcase, ds.ModelParams.CoulombTorque, simscape.Value(300, "lbf*in"))
      verifyEqual(testcase, ds.ModelParams.ViscousCoefficient, simscape.Value(1, "lbf*in/rpm"))

    end  % function

    function Test_DataSet_invalid_block_type(testcase)
      % Pass a block that exists but is not a Rotational Friction block.
      model_filename = mus2.FileUtil.getUnusedFilename("temp_RotFric_wrongtype.mdl");
      [~, model_name, ~] = fileparts(model_filename);
      new_system(model_name)
      add_block("fl_lib/Mechanical/Rotational Elements/Rotational Spring", model_name + "/Spring")
      save_system(model_name)
      addTeardown(testcase, @() cleanup())
      function cleanup
        % save_system writes the default format (.slx), not the extension of model_filename.
        saved_filename = get_param(model_name, "FileName");
        bdclose(model_name)
        if isfile(saved_filename), delete(saved_filename); end
      end  % nested function
      block_path = model_name + "/Spring";
      verifyError(testcase, ...
        @() mus2.app.RotationalFrictionTorque.RotationalFrictionTorqueDataSet(BlockPath=block_path), ...
        "RotationalFrictionTorqueDataSet:InvalidBlock")
    end  % function

  end  % methods
end  % classdef
