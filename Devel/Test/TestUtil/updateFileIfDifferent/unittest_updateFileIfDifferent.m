classdef unittest_updateFileIfDifferent < matlab.unittest.TestCase
  % Class-based unit test of the helpers that decide whether to update files under version control.

  % Copyright 2026 The MathWorks, Inc.

  properties
    Folder (1,1) string
  end  % properties

  methods (TestMethodSetup)
    function create_folder(testcase)
      testcase.Folder = string(tempname);
      mkdir(testcase.Folder)
      addTeardown(testcase, @() rmdir(testcase.Folder, "s"))
    end  % function
  end  % methods

  methods (Test)

    %% isSameContent

    function Test_isSameContent_png_pixels_not_bytes(testcase)
      % The same image saved with different compression has different bytes but the same content.
      img = uint8(randi(255, 20, 30, 3));
      a = fullfile(testcase.Folder, "a.png");
      b = fullfile(testcase.Folder, "b.png");
      imwrite(img, a, "Compression", "none")
      imwrite(img, b)
      verifyTrue(testcase, mus2.TestUtil.isSameContent(a, b))
    end  % function

    function Test_isSameContent_png_different_pixel(testcase)
      img = uint8(zeros(10, 10, 3));
      a = fullfile(testcase.Folder, "a.png");
      b = fullfile(testcase.Folder, "b.png");
      imwrite(img, a)
      img(5, 5, 1) = 1;
      imwrite(img, b)
      verifyFalse(testcase, mus2.TestUtil.isSameContent(a, b))
    end  % function

    function Test_isSameContent_png_different_size(testcase)
      a = fullfile(testcase.Folder, "a.png");
      b = fullfile(testcase.Folder, "b.png");
      imwrite(uint8(zeros(10, 10, 3)), a)
      imwrite(uint8(zeros(7, 7, 3)), b)
      verifyFalse(testcase, mus2.TestUtil.isSameContent(a, b))
    end  % function

    function Test_isSameContent_text_ignores_line_endings(testcase)
      a = fullfile(testcase.Folder, "a.txt");
      b = fullfile(testcase.Folder, "b.txt");
      fid = fopen(a, "w"); fwrite(fid, "x" + string(char(13)) + string(newline) + "y"); fclose(fid);
      fid = fopen(b, "w"); fwrite(fid, "x" + string(newline) + "y"); fclose(fid);
      verifyTrue(testcase, mus2.TestUtil.isSameContent(a, b))
    end  % function

    function Test_isSameContent_text_different(testcase)
      a = fullfile(testcase.Folder, "a.txt");
      b = fullfile(testcase.Folder, "b.txt");
      writelines("one", a)
      writelines("two", b)
      verifyFalse(testcase, mus2.TestUtil.isSameContent(a, b))
    end  % function

    %% updateFileIfDifferent

    function Test_update_missing_destination(testcase)
      generated = fullfile(testcase.Folder, "new.png");
      destination = fullfile(testcase.Folder, "sub", "tracked.png");
      imwrite(uint8(zeros(4, 4, 3)), generated)
      Updated = mus2.TestUtil.updateFileIfDifferent(generated, destination, AllowUpdate=true);
      verifyTrue(testcase, Updated)
      verifyTrue(testcase, isfile(destination))
    end  % function

    function Test_update_same_content_keeps_file(testcase)
      generated = fullfile(testcase.Folder, "new.png");
      destination = fullfile(testcase.Folder, "tracked.png");
      img = uint8(randi(255, 8, 8, 3));
      imwrite(img, generated)
      imwrite(img, destination, "Compression", "none")  % Same pixels, different bytes.
      bytes_before = dir(destination).bytes;
      Updated = mus2.TestUtil.updateFileIfDifferent(generated, destination, AllowUpdate=true);
      verifyFalse(testcase, Updated)
      verifyEqual(testcase, dir(destination).bytes, bytes_before)
    end  % function

    function Test_update_different_content_overwrites(testcase)
      generated = fullfile(testcase.Folder, "new.png");
      destination = fullfile(testcase.Folder, "tracked.png");
      imwrite(uint8(ones(6, 6, 3)), generated)
      imwrite(uint8(zeros(9, 9, 3)), destination)
      Updated = mus2.TestUtil.updateFileIfDifferent(generated, destination, AllowUpdate=true);
      verifyTrue(testcase, Updated)
      verifyTrue(testcase, mus2.TestUtil.isSameContent(generated, destination))
    end  % function

    function Test_no_update_when_not_allowed(testcase)
      generated = fullfile(testcase.Folder, "new.png");
      destination = fullfile(testcase.Folder, "tracked.png");
      imwrite(uint8(ones(6, 6, 3)), generated)
      imwrite(uint8(zeros(9, 9, 3)), destination)
      before = dir(destination).bytes;
      Updated = mus2.TestUtil.updateFileIfDifferent(generated, destination, AllowUpdate=false);
      verifyFalse(testcase, Updated)
      verifyEqual(testcase, dir(destination).bytes, before)
    end  % function

    function Test_no_update_when_not_allowed_and_missing(testcase)
      generated = fullfile(testcase.Folder, "new.png");
      destination = fullfile(testcase.Folder, "tracked.png");
      imwrite(uint8(ones(6, 6, 3)), generated)
      Updated = mus2.TestUtil.updateFileIfDifferent(generated, destination, AllowUpdate=false);
      verifyFalse(testcase, Updated)
      verifyFalse(testcase, isfile(destination))
    end  % function

    %% needsRegeneration and canUpdateTrackedFiles

    function Test_needsRegeneration_missing_file_is_always_true(testcase)
      verifyTrue(testcase, mus2.TestUtil.needsRegeneration(fullfile(testcase.Folder, "missing.png")))
    end  % function

    function Test_needsRegeneration_existing_file_follows_platform(testcase)
      f = fullfile(testcase.Folder, "exists.png");
      imwrite(uint8(zeros(2, 2, 3)), f)
      verifyEqual(testcase, mus2.TestUtil.needsRegeneration(f), mus2.TestUtil.canUpdateTrackedFiles)
    end  % function

    function Test_canUpdateTrackedFiles_environment_variable(testcase)
      old = getenv("MUS2_UPDATE_TRACKED_FILES");
      addTeardown(testcase, @() setenv("MUS2_UPDATE_TRACKED_FILES", old))
      setenv("MUS2_UPDATE_TRACKED_FILES", "1")
      verifyTrue(testcase, mus2.TestUtil.canUpdateTrackedFiles)
      setenv("MUS2_UPDATE_TRACKED_FILES", "0")
      verifyEqual(testcase, mus2.TestUtil.canUpdateTrackedFiles, ispc)
    end  % function

  end  % methods
end  % classdef
