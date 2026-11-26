classdef unittest_getTestOutputFolder < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_error_1(testcase)
      verifyError(testcase, @() mus2.TestUtil.getTestOutputFolder, "MATLAB:minrhs")
    end  % function

    function Test_error_2(testcase)
      verifyError(testcase, @() mus2.TestUtil.getTestOutputFolder("../x"), "getTestOutputFolder:InvalidName")
      verifyError(testcase, @() mus2.TestUtil.getTestOutputFolder("a\b"), "getTestOutputFolder:InvalidName")
    end  % function

    function Test_creates_folder_in_tempdir(testcase)
      name = "unittest_getTestOutputFolder_" + string(randi(1e9));
      folder = mus2.TestUtil.getTestOutputFolder(name);
      addTeardown(testcase, @() rmdir(folder))
      verifyTrue(testcase, isfolder(folder))
      verifyTrue(testcase, startsWith(folder, string(tempdir)))
      verifyTrue(testcase, endsWith(folder, name))
    end  % function

    function Test_same_name_same_folder(testcase)
      name = "unittest_getTestOutputFolder_" + string(randi(1e9));
      folder_1 = mus2.TestUtil.getTestOutputFolder(name);
      addTeardown(testcase, @() rmdir(folder_1))
      folder_2 = mus2.TestUtil.getTestOutputFolder(name);
      verifyEqual(testcase, folder_2, folder_1)
    end  % function

    function Test_not_under_current_folder(testcase)
      name = "unittest_getTestOutputFolder_" + string(randi(1e9));
      folder = mus2.TestUtil.getTestOutputFolder(name);
      addTeardown(testcase, @() rmdir(folder))
      verifyFalse(testcase, startsWith(folder, string(pwd) + filesep))
    end  % function

  end  % methods

end  % classdef
