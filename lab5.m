%% Lab 5: Edge Detection and Segmentation
% Course: Mathematical Algorithms (DSP) — Image Processing Labs
% Learning outcomes
% - Relate edges to high-frequency components.
% - Apply gradient-based and zero-crossing operators.
% - Perform automatic thresholding (Otsu) and simple segmentation.
% HOW TO SUBMIT: Include screenshots and short explanations for each section in the GitHub. Submit only the GitHub URL.
% -------------------------------------------------------------------------
close all; clear; clc;

%% Make paths robust: save figures next to this script, regardless of pwd
try
    thisFile = mfilename('fullpath');           % works for .m scripts
catch
    thisFile = '';                              % safety for older MATLABs
end
if ~isempty(thisFile)
    scriptDir = fileparts(thisFile);
else
    % Likely running as Live Script (.mlx) or from cell mode; fall back to pwd
    scriptDir = pwd;
end

outdir = fullfile(scriptDir, 'figures');
if ~exist(outdir,'dir')
    mkdir(outdir);
end

%% 0) Load image (fallback to cameraman if peppers not found)
if exist(fullfile(scriptDir,'peppers.png'),'file')
    I_rgb = imread(fullfile(scriptDir,'peppers.png'));
elseif exist('peppers.png','file')
    I_rgb = imread('peppers.png');
else
    I_rgb = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I_rgb));

%% 1) Basic derivative filters (Sobel, Prewitt)
% These approximate horizontal/vertical image gradients; edges -> large gradient magnitude (high-freq content).
edges_sobel   = edge(I,'Sobel');
edges_prewitt = edge(I,'Prewitt');

f1 = figure; montage({edges_sobel, edges_prewitt},'Size',[1 2]);
title('Sobel | Prewitt edges');
saveas(f1, fullfile(outdir,'edges_sobel_prewitt.png'));

%% 2) Canny detector (multi-stage: Gaussian smoothing + gradient + NMS + hysteresis)
% Tweak thresholds if needed; [low high] in normalized [0,1].
edges_canny = edge(I,'Canny',[0.05 0.2]);
f2 = figure; imshow(edges_canny); title('Canny edges');
saveas(f2, fullfile(outdir,'edges_canny.png'));

%% 3) Laplacian of Gaussian (LoG) — zero-crossing operator
% Alternative sigma can be set via edge(I,'log',thr,sigma)
edges_log = edge(I,'log'); % default sigma ~ 2.0
f3 = figure; imshow(edges_log); title('Laplacian of Gaussian (LoG) edges');
saveas(f3, fullfile(outdir,'edges_log.png'));

%% 4) Edge map → segmentation (Otsu threshold)
% Otsu finds a global threshold that maximizes inter-class variance on histogram.
level = graythresh(I);           % Otsu method (in [0,1])
BW = imbinarize(I, level);
f4 = figure; montage({I, BW},'Size',[1 2]);
title(sprintf('Original | Otsu binary (T=%.3f)',level));
saveas(f4, fullfile(outdir,'otsu_original_vs_binary.png'));

%% 5) Simple cleanup + labeling
% Morphological cleanups: remove small specks, fill small holes, open to smooth.
BW_clean = bwareaopen(BW, 50);               % remove small blobs (<50 px)
BW_fill  = imfill(BW_clean,'holes');         % fill holes
se = strel('disk',2);
BW_open  = imopen(BW_fill, se);              % smooth boundaries

[L, num] = bwlabel(BW_open);
RGB = label2rgb(L, 'turbo', 'k', 'shuffle');

f5a = figure; imshow(BW_open); title('Segmented mask (cleaned)');
saveas(f5a, fullfile(outdir,'segmentation_mask_clean.png'));

f5b = figure; imshow(RGB); title(['Labeled regions: ', num2str(num)]);
saveas(f5b, fullfile(outdir,'segmentation_labeled_regions.png'));

fprintf('Saved figures to: %s\n', outdir);
