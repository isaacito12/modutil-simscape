classdef unittest_getLocalTopFolder < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)
    % Functions in this "Test" section are the tests.

    %% Minimum quality check

    function Test_default(testcase)
      actual = mus2.TestUtil.getLocalTopFolder;
      verifyClass(testcase, actual, "pattern")
    end  % function

    % Error cases

    function Test_error_1(testcase)
      verifyError(testcase, @() mus2.TestUtil.getLocalTopFolder(Unknown="x"), "MATLAB:TooManyInputs")
    end  % function

    % Tests
    % Only the folders for the current platform are used, so the same list is given to both.

    function Test_match_folder_and_subfolder(testcase)
      TopFolder = mus2.TestUtil.getLocalTopFolder(WindowsFolders="/top", LinuxFolders="/top");
      verifyTrue(testcase, startsWith("/top", TopFolder))
      verifyTrue(testcase, startsWith("/top" + string(filesep) + "sub", TopFolder))
    end  % function

    function Test_not_match_similar_name(testcase)
      TopFolder = mus2.TestUtil.getLocalTopFolder(WindowsFolders="/top", LinuxFolders="/top");
      verifyFalse(testcase, startsWith("/top2", TopFolder))
      verifyFalse(testcase, startsWith("/other", TopFolder))
    end  % function

    function Test_trailing_separator_is_ignored(testcase)
      TopFolder = mus2.TestUtil.getLocalTopFolder(WindowsFolders="/top/", LinuxFolders="/top/");
      verifyTrue(testcase, startsWith("/top" + string(filesep) + "sub", TopFolder))
    end  % function

    function Test_multiple_folders(testcase)
      folders = ["/top1", "/top2"];
      TopFolder = mus2.TestUtil.getLocalTopFolder(WindowsFolders=folders, LinuxFolders=folders);
      verifyTrue(testcase, startsWith("/top1", TopFolder))
      verifyTrue(testcase, startsWith("/top2", TopFolder))
      verifyFalse(testcase, startsWith("/top3", TopFolder))
    end  % function

    function Test_no_folder_matches_nothing(testcase)
      TopFolder = mus2.TestUtil.getLocalTopFolder(WindowsFolders=strings(1,0), LinuxFolders=strings(1,0));
      verifyFalse(testcase, startsWith("/top", TopFolder))
      verifyFalse(testcase, startsWith("", TopFolder))
      verifyTrue(testcase, mus2.TestUtil.isNonLocal(TopFolder))
    end  % function

  end  % methods
end  % classdef
