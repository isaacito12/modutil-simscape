classdef unittest_checkMatlabRelease < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_error_1(testcase)
      verifyError(testcase, @() mus2.TestUtil.checkMatlabRelease("R2026b"), "MATLAB:TooManyInputs")
    end  % function

    function PassingTest_1(testcase)
      % The current release is accepted.
      current_release = string(matlabRelease().Release);
      verifyWarningFree(testcase, @() mus2.TestUtil.checkMatlabRelease(ExpectedRelease=current_release))
    end  % function

    function PassingTest_2(testcase)
      % The branch's release is the one the tests run with.
      verifyWarningFree(testcase, @() mus2.TestUtil.checkMatlabRelease)
    end  % function

    function PassingTest_3(testcase)
      % Several expected releases: the current release must be one of them.
      current_release = string(matlabRelease().Release);
      verifyWarningFree(testcase, @() mus2.TestUtil.checkMatlabRelease( ...
        ExpectedRelease=["R2000a", current_release, "R2999b"]))
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @() mus2.TestUtil.checkMatlabRelease(ExpectedRelease=string.empty), ...
        "MATLAB:validators:mustBeNonempty")
    end  % function

    function Test_other_release_error_1(testcase)
      testcase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("MUS_ALLOW_OTHER_MATLAB_RELEASE", "0"))
      verifyError(testcase, @() mus2.TestUtil.checkMatlabRelease(ExpectedRelease="R2000a"), ...
        "checkMatlabRelease:OtherRelease")
    end  % function

    function Test_other_release_error_2(testcase)
      % The message lists all the expected releases.
      testcase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("MUS_ALLOW_OTHER_MATLAB_RELEASE", "0"))
      try
        mus2.TestUtil.checkMatlabRelease(ExpectedRelease=["R2000a", "R2000b"])
        ME = MException("none:none", "No error");
      catch ME
      end  % try
      verifySubstring(testcase, string(ME.message), "R2000a or R2000b")
    end  % function

    function Test_other_release_warning_1(testcase)
      testcase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("MUS_ALLOW_OTHER_MATLAB_RELEASE", "1"))
      verifyWarning(testcase, @() mus2.TestUtil.checkMatlabRelease(ExpectedRelease="R2000a"), ...
        "checkMatlabRelease:OtherRelease")
    end  % function

  end  % methods

end  % classdef
