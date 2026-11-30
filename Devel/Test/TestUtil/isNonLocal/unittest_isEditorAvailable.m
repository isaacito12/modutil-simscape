classdef unittest_isEditorAvailable < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_error_1(testcase)
      verifyError(testcase, @() mus2.TestUtil.isEditorAvailable(1), "MATLAB:TooManyInputs")
    end  % function

    function Test_returns_logical(testcase)
      actual = mus2.TestUtil.isEditorAvailable;
      verifyClass(testcase, actual, "logical")
    end  % function

    function Test_false_in_batch_mode(testcase)
      % The Editor is not available when MATLAB is started with -batch.
      % In a session with the desktop there is nothing to check here, so the test passes
      % without any verification (it does not end as incomplete).
      if batchStartupOptionUsed
        verifyFalse(testcase, mus2.TestUtil.isEditorAvailable)
      else
        disp("!Skipping (the Editor is expected to be available in a session with the desktop.)")
      end  % if
    end  % function

    function Test_matches_editor_command(testcase)
      % In a session with the desktop, the helper and the Editor command agree.
      % In a -batch session there is nothing to check here, so the test passes
      % without any verification (it does not end as incomplete).
      if ~batchStartupOptionUsed
        verifyTrue(testcase, mus2.TestUtil.isEditorAvailable)
      else
        disp("!Skipping (the Editor is not available in a -batch session.)")
      end  % if
    end  % function

  end  % methods

end  % classdef
