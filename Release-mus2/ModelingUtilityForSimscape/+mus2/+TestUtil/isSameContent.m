function TrueOrFalse = isSameContent(FileA, FileB)
% Check if two files have the same content.
%
% For PNG files, this compares the decoded pixels, the color map, and the transparency, not the bytes.
% Different compression of the same image is the same content. Images of different sizes are different.
% For other files, this compares the text after changing the line endings to the same.
%
% Example
%   mus2.TestUtil.isSameContent("a.png", "b.png")

% Copyright 2026 The MathWorks, Inc.

arguments (Input)
  FileA (1,1) string {mustBeFile}
  FileB (1,1) string {mustBeFile}
end  % arguments

arguments (Output)
  TrueOrFalse (1,1) logical
end  % arguments

[~, ~, extA] = fileparts(FileA);
[~, ~, extB] = fileparts(FileB);

if lower(extA) == ".png" && lower(extB) == ".png"
  [imageA, mapA, alphaA] = imread(FileA);
  [imageB, mapB, alphaB] = imread(FileB);
  TrueOrFalse = isequal(imageA, imageB) && isequal(mapA, mapB) && isequal(alphaA, alphaB);

  return

end  % if

textA = strrep(string(fileread(FileA)), char([13 10]), newline);
textB = strrep(string(fileread(FileB)), char([13 10]), newline);
TrueOrFalse = textA == textB;

end  % function
