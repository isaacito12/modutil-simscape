classdef uiTest_BaseWorkspaceStructParameterUI < matlab.uitest.TestCase
  % Class-based unit test for app

  % Overview of App Testing Framework
  % https://www.mathworks.com/help/matlab/matlab_prog/overview-of-app-testing-framework.html
  %
  % Table of Verifications, Assertions, and Other Qualifications
  % https://www.mathworks.com/help/matlab/matlab_prog/types-of-qualifications.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2026 The MathWorks, Inc.

  properties
    % Some of the tests in this class run only if test is running locally under the LocalTopFolder.
    LocalTopFolder (1,1) pattern = mus2.TestUtil.getLocalTopFolder
  end  % properties

  methods (TestMethodSetup)
    % Functions in this "TestMethodSetup" section always run before
    % each test defined in the "Test" section runs.

    function test_method_setup_1(testcase)
      %%
      % Close all before test
      close all
      bdclose all

      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAllAfterTest)
      function closeAllAfterTest
        % Close all figure windows. This closes not only the test targets but also other figure windows.
        figs = findall(0, Type="Figure");
        if not(any(isempty(figs)))
          disp("Deleting figures (" + numel(figs) + ")")
          delete(figs)
        end  % if
        bdclose all
      end  % nested function
    end  % function

  end  % methods

  methods (Test)
    % Functions in the Test section are the tests.
    % Before a function in this section runs, the functions defined in the TestMethodSetup section run.

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    % Warnings can be displayed even when the app opens and starts working seemingly normally.
    % Make sure there is no warning when opening an app.

    function clean_launch_1(testcase)
      verifyWarningFree(testcase, @DemoApp_BaseWorkspaceStructParameterUI_1_simplest)
    end  % function

    function clean_launch_2(testcase)
      verifyWarningFree(testcase, @DemoApp_BaseWorkspaceStructParameterUI_2)
    end  % function

    %% Gesture test

    function Gesture_1_1_1(testcase)
      % A valid name of a variable which does not exist: no error. Get stays enabled (the variable
      % may be created later), Open is disabled, and the tooltip tells why.
      evalin("base", "clear dummy_variable_1")
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;
      ui = app.BaseWorkspaceStructParameterUI_1;

      verifyWarningFree(testcase, @() type(testcase, ui.StructNameDropDownUI.MainDropDown, "dummy_variable_1"))

      verifyEqual(testcase, string(ui.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "on")
      verifyEqual(testcase, string(ui.OpenVariablesEditorButtonUI.MainButton.Enable), "off")
      verifyEqual(testcase, string(ui.StructNameDropDownUI.MainDropDown.Tooltip), "Not found in the base workspace: dummy_variable_1")
    end  % function

    function Gesture_1_1_2(testcase)
      % A variable which exists: Get and Open are enabled, and the tooltip is the help text.
      evalin("base", "dummy_variable_1 = struct; dummy_variable_1.A = 2;")
      addTeardown(testcase, @() evalin("base", "clear dummy_variable_1"))
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;
      ui = app.BaseWorkspaceStructParameterUI_1;

      type(testcase, ui.StructNameDropDownUI.MainDropDown, "dummy_variable_1")

      verifyEqual(testcase, string(ui.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "on")
      verifyEqual(testcase, string(ui.OpenVariablesEditorButtonUI.MainButton.Enable), "on")
      verifySubstring(testcase, string(ui.StructNameDropDownUI.MainDropDown.Tooltip), "Specify a struct or a class object")

      % A field path of the variable.
      type(testcase, ui.StructNameDropDownUI.MainDropDown, "dummy_variable_1.A")
      verifyEqual(testcase, string(ui.OpenVariablesEditorButtonUI.MainButton.Enable), "on")
    end  % function

    function Gesture_1_1_3(testcase)
      % A text which is not a variable name or a field path is not evaluated: no error, and Get and
      % Open are disabled.
      evalin("base", "clear Injected")
      addTeardown(testcase, @() evalin("base", "clear Injected"))
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;
      ui = app.BaseWorkspaceStructParameterUI_1;

      verifyWarningFree(testcase, @() type(testcase, ui.StructNameDropDownUI.MainDropDown, "assignin('base', 'Injected', 1)"))

      verifyFalse(testcase, evalin("base", "exist(""Injected"", ""var"")") == 1)
      verifyEqual(testcase, string(ui.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "off")
      verifyEqual(testcase, string(ui.OpenVariablesEditorButtonUI.MainButton.Enable), "off")
      verifyEqual(testcase, string(ui.StructNameDropDownUI.MainDropDown.Tooltip), "Invalid variable name: assignin('base', 'Injected', 1)")

      % A valid name afterwards enables Get again.
      type(testcase, ui.StructNameDropDownUI.MainDropDown, "SomeParams")
      verifyEqual(testcase, string(ui.GetParametersFromBaseWorkspaceUI.MainButton.Enable), "on")
    end  % function

    % -------------------------------------------------------------------------

    function Gesture_1_2(~)
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;

      % Instead of clicking the "Select file..." button
      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = "";

    end  % function

    %% Parameter file

    function ParameterFile_evaluated_folderRestored(testcase)
      % The file is evaluated in the base workspace in its folder, and the current folder is restored.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      writelines("FileFolderParams = struct(Folder=string(pwd));", fullfile(folder, "folderParams.m"))
      addTeardown(testcase, @() evalin("base", "clear FileFolderParams"))
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;
      current_folder = pwd;

      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = fullfile(folder, "folderParams.m");

      verifyEqual(testcase, evalin("base", "FileFolderParams.Folder"), folder)
      verifyEqual(testcase, pwd, current_folder)
    end  % function

    function ParameterFile_throws_folderRestored(testcase)
      % A file which throws: its error goes to the caller unchanged, and the current folder is restored.
      folder = string(applyFixture(testcase, matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
      writelines("error(""test:broken"", ""The parameter file is broken."")", fullfile(folder, "brokenParams.m"))
      app = DemoApp_BaseWorkspaceStructParameterUI_1_simplest;
      current_folder = pwd;

      verifyError(testcase, @setFile, "test:broken")
      verifyEqual(testcase, pwd, current_folder)

      function setFile
        app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = fullfile(folder, "brokenParams.m");
      end  % nested function
    end  % function

    function Gesture_2_1(testcase)
      if mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping (the test is not running within the specified local path.)")

        return

      end  %if

      app = DemoApp_BaseWorkspaceStructParameterUI_2;

      paramfile1 = mus2.FileUtil.getFileFullPath("BaseWorkspaceStructParameterUI_SampleParams1.m");
      paramfile2 = mus2.FileUtil.getFileFullPath("BaseWorkspaceStructParameterUI_SampleParams2.m");

      % Instead of clicking the "Select file..." button
      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = paramfile1;
      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = paramfile2;

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, "")

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, replace(paramfile1, ("/"|"\"), " > "))
      type(testcase, app.BaseWorkspaceStructParameterUI_1.StructNameDropDownUI.MainDropDown, "sample_struct1")
      press(testcase, app.BaseWorkspaceStructParameterUI_1.GetParametersFromBaseWorkspaceUI.MainButton)
      % This opens the Variables window (a.k.a. Variables Editor).
      press(testcase, app.BaseWorkspaceStructParameterUI_1.OpenVariablesEditorButtonUI.MainButton)  % !attention: locally works, but can fail in CI.
      % !todo: Close the Variables window here.

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, "")

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, replace(paramfile2, ("/"|"\"), " > "))
      type(testcase, app.BaseWorkspaceStructParameterUI_1.StructNameDropDownUI.MainDropDown, "sample_struct2.component5")
      % This opens the Variables window (a.k.a. Variables Editor).
      press(testcase, app.BaseWorkspaceStructParameterUI_1.OpenVariablesEditorButtonUI.MainButton)
      % !todo: Close the Variables window here.

    end  % function

    function Gesture_2_2(testcase)
      if mus2.TestUtil.isNonLocal(testcase.LocalTopFolder)
        disp("!Skipping (the test is not running within the specified local path.)")

        return

      end  %if

      % This test uses the MATLAB Editor. Within the local folder, MATLAB must start with the desktop.
      assertTrue(testcase, mus2.TestUtil.isEditorAvailable, ...
        "The MATLAB Editor is not available. Start MATLAB with the desktop (not -batch) for the local tests.")
      app = DemoApp_BaseWorkspaceStructParameterUI_2;

      paramfile1 = mus2.FileUtil.getFileFullPath("BaseWorkspaceStructParameterUI_SampleParams1.m");
      paramfile2 = mus2.FileUtil.getFileFullPath("BaseWorkspaceStructParameterUI_SampleParams2.m");

      % Instead of clicking the "Select file..." button
      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = paramfile1;
      app.BaseWorkspaceStructParameterUI_1.ParameterFileFullPath = paramfile2;

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, replace(paramfile1, ("/"|"\"), " > "))
      % This opens the file in the editor.
      press(testcase, app.BaseWorkspaceStructParameterUI_1.EditFileButtonUI.MainButton)  % !test-target. !attention: locally works, but can fail in CI.
      % Close the currently active file in the editor.
      close(matlab.desktop.editor.getActive)

      choose(testcase, app.BaseWorkspaceStructParameterUI_1.ParameterFileDropDownUI.MainDropDown, replace(paramfile2, ("/"|"\"), " > "))
      % This opens the file in the editor.
      press(testcase, app.BaseWorkspaceStructParameterUI_1.EditFileButtonUI.MainButton)  % !test-target
      % Close the currently active file in the editor.
      close(matlab.desktop.editor.getActive)

    end  % function

  end  % methods
end  % classdef
