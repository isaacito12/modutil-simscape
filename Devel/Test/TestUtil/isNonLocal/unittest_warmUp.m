classdef unittest_warmUp < matlab.unittest.TestCase
  % Class-based unit test

  % Author Class-Based Unit Tests in MATLAB
  % https://www.mathworks.com/help/matlab/matlab_prog/author-class-based-unit-tests-in-matlab.html
  %
  % matlab.unittest.TestCase Class
  % https://www.mathworks.com/help/matlab/ref/matlab.unittest.testcase-class.html

  % Copyright 2026 The MathWorks, Inc.

  methods (Test)

    function Test_uses_fresh_simulink_folders_for_the_session(testcase)
      old = Simulink.fileGenControl("getConfig");
      cache_old = string(old.CacheFolder);
      codegen_old = string(old.CodeGenFolder);
      addTeardown(testcase, @() Simulink.fileGenControl("set", ...
        CacheFolder=cache_old, CodeGenFolder=codegen_old, createDir=true))
      id = "MATLAB:graphics:HardwareUnavailable";
      old_warning = warning("off", id);
      addTeardown(testcase, @() warning(old_warning))
      working_folder = string(pwd);

      mus2.TestUtil.warmUp

      root = mus2.TestUtil.getTestOutputFolder("simulink-cache");
      cache = string(Simulink.fileGenControl("get", "CacheFolder"));
      codegen = string(Simulink.fileGenControl("get", "CodeGenFolder"));
      verifyTrue(testcase, startsWith(cache, root))
      verifyTrue(testcase, startsWith(codegen, root))
      verifyNotEqual(testcase, cache, codegen)
      verifyTrue(testcase, isfolder(cache))
      verifyTrue(testcase, isfolder(codegen))
      verifyFalse(testcase, isfolder(fullfile(working_folder, "slprj")))

      % A second call keeps the same folders.
      mus2.TestUtil.warmUp
      verifyEqual(testcase, string(Simulink.fileGenControl("get", "CacheFolder")), cache)
    end  % function

    function Test_runs_twice_and_leaves_no_figures(testcase)
      % The hardware-unavailable warning is expected on a machine without graphics
      % acceleration. It is turned off here only to keep the test output clean.
      id = "MATLAB:graphics:HardwareUnavailable";
      old = warning("off", id);
      addTeardown(testcase, @() warning(old))
      before = numel(findall(groot, Type="Figure"));

      mus2.TestUtil.warmUp
      mus2.TestUtil.warmUp

      after = numel(findall(groot, Type="Figure"));
      verifyEqual(testcase, after, before)
    end  % function

    function Test_old_run_folders_are_deleted_1(testcase)
      % Run folders of earlier sessions that are more than one day old are deleted, and
      % a folder that is not old is kept. The deletion does not cause an error or a warning
      % even if another MATLAB process deletes the same folder at the same time (the deletion
      % uses the rmdir form that returns a status).
      if ~isunix
        disp("!Skipping (this test uses touch, which is available on Linux and macOS.)")

        return

      end  % if

      old = Simulink.fileGenControl("getConfig");
      cache_old = string(old.CacheFolder);
      codegen_old = string(old.CodeGenFolder);
      addTeardown(testcase, @() Simulink.fileGenControl("set", ...
        CacheFolder=cache_old, CodeGenFolder=codegen_old, createDir=true))
      id = "MATLAB:graphics:HardwareUnavailable";
      old_warning = warning("off", id);
      addTeardown(testcase, @() warning(old_warning))

      % Use folders outside of the test output folder so that warmUp creates new ones.
      outside = string(tempname);
      mkdir(outside)
      addTeardown(testcase, @() rmdir(outside, "s"))
      Simulink.fileGenControl("set", CacheFolder=fullfile(outside, "cache"), ...
        CodeGenFolder=fullfile(outside, "codegen"), createDir=true)

      root = mus2.TestUtil.getTestOutputFolder("simulink-cache");
      old_folder = fullfile(root, "run-old-" + randi(1e9));
      new_folder = fullfile(root, "run-new-" + randi(1e9));
      mkdir(old_folder)
      mkdir(new_folder)
      addTeardown(testcase, @() rmdir(new_folder, "s"))
      stamp = string(datetime("now") - days(3), "yyyyMMddHHmm");
      status = system("touch -t " + stamp + " '" + old_folder + "'");
      assert(status == 0)

      verifyWarningFree(testcase, @mus2.TestUtil.warmUp)

      verifyFalse(testcase, isfolder(old_folder))
      verifyTrue(testcase, isfolder(new_folder))
    end  % function

  end  % methods

end  % classdef
