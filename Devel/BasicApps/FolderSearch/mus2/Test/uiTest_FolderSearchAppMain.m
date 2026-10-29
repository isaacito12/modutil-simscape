classdef uiTest_FolderSearchAppMain < matlab.uitest.TestCase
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

    %% Minimum quality check
    % Check that models, scripts, functions, and classes run right out of the box.

    % Warnings can be displayed even when the app opens and starts working seemingly normally.
    % Make sure there is no warning when opening an app.

    function clean_launch_1(testcase)
      verifyWarningFree(testcase, @mus2.SearchUtil.FolderSearchAppMain)
    end  % function

    function Test_error_1(testcase)
      verifyError(testcase, @test_target, "MATLAB:validators:mustBeFolder")
      function test_target
        mus2_FolderSearchApp(TopFolder="test_test_test")  % !test-target
      end  % nested function
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @test_target, "MATLAB:validators:mustBeFolder")
      function test_target
        mus2.SearchUtil.FolderSearchAppMain(TopFolder="test_test_test")  % !test-target
      end  % nested function
    end  % function

    %% Tests

    function PassingTest_1(testcase)
      %%
      app = mus2_FolderSearchApp();  % !test-target
      verifyTrue(testcase, app.GUIReady)
    end  % function

    function PassingTest_2(testcase)
      %%
      source_fullpath = mus2.FileUtil.getFileFullPath("uiTest_FolderSearchAppMain.m");

      targetfolder_fullpath = extractBefore(source_fullpath, ("/"|"\") + "Devel");
      targetfolder_fullpath = fullfile(targetfolder_fullpath, "Devel", "Test", "ForTesting");

      app = mus2_FolderSearchApp(SearchFolderName="test-result", TopFolder=targetfolder_fullpath);  % !test-target
      verifyTrue(testcase, app.GUIReady)
    end  % function

    %% Gesture test

    function Gesture_1(testcase)
      app = mus2.SearchUtil.FolderSearchAppMain(SearchFolderName="test-result");

      % Press the Search button. A new window for the search result must open.
      press(testcase, app.SearchButtonUI.MainButton)
    end  % function

    function Gesture_2(testcase)
      app = mus2.SearchUtil.FolderSearchAppMain;

      % Press the "Copy command" button.
      press(testcase, app.CopyCommandButtonUI.MainButton)

      % Get the data from the system clipboard.
      contents = clipboard("paste");

      verifyTrue(testcase, startsWith(contents, "mus2.SearchUtil.searchFolders("))
    end  % function

  end  % methods
end  % classdef
