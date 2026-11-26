classdef unittest_checkRefSubInSetParam < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html
  %
  % Test Browser
  % https://www.mathworks.com/help/matlab/ref/testbrowser-app.html

  % Copyright 2023-2026 The MathWorks, Inc.

  methods (TestMethodSetup)
    % Functions in this section always run before each test defined in the Test section runs.

    function test_method_setup_1(testcase)
      function closeAll
        close all
        bdclose all
      end  % nested function
      closeAll
      % addTeardown adds a function which always runs after each test.
      % Even if the execution of a test ends with an error, the teardown function runs.
      addTeardown(testcase, @closeAll)
    end  % function

  end  % methods

  methods (Test)

    function ErrorTest_1(testcase)
      verifyError(testcase, @test_target, "MATLAB:minrhs")
      function test_target()
        % The function requires an argument to be passed.
        mus2.ModelUtil.checkRefSubInSetParam  % !test-target
      end  % nested function
    end  % function

    function ErrorTest_2(testcase)
      verifyError(testcase, @test_target, "checkRefSubInSetParam:TooMany")
      function test_target()
        codelines = 5;
        thresh = 3;  % !test-target: Set this value to be smaller than codelines for testing.
        code_text = "set_param(ReferencedSubsystem=""testmodel_checkRefSubInSetParam_refsub1.mdl"")";
        mus2.ModelUtil.checkRefSubInSetParam( ...
          repmat(code_text, codelines, 1), ...
          MaxThreshold = thresh, ...
          DisplayInfo = true);
      end  % nested function
    end  % function

    function Test_1(testcase)
      result = mus2.ModelUtil.checkRefSubInSetParam("");  % !test-target
      verifyTrue(testcase, isempty(result))
    end  % function

    function Test_2(testcase)
      result = mus2.ModelUtil.checkRefSubInSetParam(repmat("This code text has no matching lines.", 3, 1));
      verifyTrue(testcase, isempty(result))
    end  % function

    function Test_3(testcase)
      % name-value pair, double quotes
      code_text = "set_param(ReferencedSubsystem=""testmodel_checkRefSubInSetParam_refsub1.mdl"")";
      result = mus2.ModelUtil.checkRefSubInSetParam(code_text);
      file_name = "testmodel_checkRefSubInSetParam_refsub1.mdl";
      verifyEqual(testcase, result.FileName, file_name)
      verifyEqual(testcase, result.Found, true)
      verifyEqual(testcase, result.IsRefSub, true)
    end  % function

    function Test_4(testcase)
      % name-value pair, single-quotes
      code_text = "set_param(ReferencedSubsystem='testmodel_checkRefSubInSetParam.mdl')";
      result = mus2.ModelUtil.checkRefSubInSetParam(code_text);
      file_name = "testmodel_checkRefSubInSetParam.mdl";
      verifyEqual(testcase, result.FileName, file_name)
      verifyEqual(testcase, result.Found, true)
      verifyEqual(testcase, result.IsRefSub, false)
    end  % function

    function Test_5(testcase)
      % comma separated, double quotes
      code_text = "set_param(""ReferencedSubsystem"", ""testmodel_checkRefSubInSetParam_refsub2.mdl"")";
      result = mus2.ModelUtil.checkRefSubInSetParam(code_text);
      file_name = "testmodel_checkRefSubInSetParam_refsub2.mdl";
      verifyEqual(testcase, result.FileName, file_name)
      verifyEqual(testcase, result.Found, true)
      verifyEqual(testcase, result.IsRefSub, true)
    end  % function

    function Test_6(testcase)
      % comma separated, single quotes
      code_text = "set_param('ReferencedSubsystem', 'testmodel_checkRefSubInSetParam_refsub2.mdl')";
      result = mus2.ModelUtil.checkRefSubInSetParam(code_text);
      file_name = "testmodel_checkRefSubInSetParam_refsub2.mdl";
      verifyEqual(testcase, result.FileName, file_name)
      verifyEqual(testcase, result.Found, true)
      verifyEqual(testcase, result.IsRefSub, true)
    end  % function

    %% Minimum quality check
    % Make sure that scripts, functions, classes, and models run right out of the box.

    function PassingTest_1(~)
      demo_checkRefSubInSetParam
    end  % function

  end  % methods

end  % classdef
