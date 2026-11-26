%% Demo script
% Run this script to see what the target function returns.

% Copyright 2026 The MathWorks, Inc.

block_paths = mus2.ModelUtil.findSimscapeBlocks("DemoModel_findSimscapeBlocks_1", "Mass");
disp(block_paths)

block_paths = mus2.ModelUtil.findSimscapeBlocks("DemoModel_findSimscapeBlocks_1", ["Mass", "PS Ramp"]);
disp(block_paths)

block_paths = mus2.ModelUtil.findSimscapeBlocks("DemoModel_findSimscapeBlocks_1", ["Mass", "PS Ramp", "Demo component"]);
disp(block_paths)
