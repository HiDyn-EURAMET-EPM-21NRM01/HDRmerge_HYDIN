%% ========================================================================
%  SCRIPT NAME: HDRmerge.m
%  PROJECT: 21NRM01 HiDyn
%  Funded by the European Partnership on Metrology, co-financed from the 
%  European Union’s Horizon Europe Research and Innovation Programme and by 
%  the Participating States.
%  https://www.hidyn.ptb.de
%
%  DESCRIPTION:
%  This script merges a set of Low Dynamic Range (LDR) images captured at 
%  different exposure times into a single High Dynamic Range (HDR) image.
%
%  DEPENDENCIES:
%  HDR merging functions located in a "HDR_algo" forder:
%  - best_exposure.m
%  - linear_regression.m
%  - weighted_average_texp.m
%
%  INPUTS:
%  LDR images acquired at various exposure values and .txt file listing the
%  exposure values in a column
%
%  OUTPUTS:
%  HDR image(s) saved in .mat and .hdr files
% *************************************************
%  HOW TO RUN THIS SCRIPT:
% 1. **Edit** the camera parameters : 
% dynamic range, file format, min and max thresholds

% 1B. If needed, **Edit** the CR2 / RAW files conversion into image

% 1C. If needed, **Edit** how the dark correction is applied: is it a pixel 
% per pixel subtraction (type 1), or is it an average/median subtraction 
% (type 2) ?

% 2. Run the code

% 3. Select the LDR image files and the "exposure time" txt file. 
% The LDR images must be selected in the same order as the exposure times 
% listed in the .txt file
% In the "exposure time" .txt file, exposure values are written as a single 
% column. Exposures can be written in any unit (s or ms) compatible with 
% the sV factor unit (count/s/cd*m² or count/ms/cd*m²)

% 4. (Optional) Perform a Dark correction by selecting the Dark LDR image 
% files.
% The Dark LDR images must be selected in the same order as the exposure 
% times listed in the .txt file.

% 5. Choose the HDR merging algorithm

% 6. (Optional) Choose a name for saving the HDR image in .mat and in .hdr 
% format.
% *************************************************
%
%  AUTHORS:     Alice Dupiau, Lou Gevaux
%  AFFILIATION: Conservatoire National des Arts et Métiers, France
%
%  VERSION:     1.4
%  DATE CREATED: 2023-10-31
%  LAST UPDATED: 2025-11-26
%
%  LICENSE:
%  This code is licensed under the MIT License.
%  Copyright (c) 2025 EPM 21NRM01 HiDyn
%  See the LICENSE file in the project root for full license text.
%
%  GITHUB REPO:
%  https://github.com/HiDyn-EURAMET-EPM-21NRM01/HDRmerge_HYDIN.git%
%  FULL DOCUMENTATION with useful technical details
%  https://hal
%  DOI: 
%
% ========================================================================
%% ===== 1. Camera, luminous responsivity, file type and thresholds =====
list = {'Camera 1', 'Camera 2', 'Camera 3 (.CR2)'};  % fixed label
[Numcam,tf] = listdlg('PromptString','Select a Camera','ListString',list,'SelectionMode','single');
assert(tf==1,'No camera selected.');

switch Numcam
    case 1
        nbits = 16;                 % LDR dynamic range
        sV = 1;                     % luminous responsivity: luminance to count/ms conversion factor
        Dmin = 0.03*2^nbits;        % min threshold - typical 3% to 10%
        Dmax = 0.93*2^nbits;        % max threshold - typical 85% to 95%
        ImageFormat = '*.png';
    case 2
        nbits = 12; 
        sV = 1;
        Dmin = 0.07*2^nbits;
        Dmax = 0.85*2^nbits;
        ImageFormat = '*.png';
    case 3
        % CR2 path (use raw2rgb with camera space, neutral WB, no tone)
        nbits = 16; 
        sV = 1;      
        Dmin = 0.125*2^nbits;       % 0.125 works well with Canon; Nikon may prefer lower
        Dmax = 0.70*2^nbits;        % 0.70 measured proper for Canon/Nikon at EPFL 
        ImageFormat = '*.CR2';
    otherwise
        error('Invalid selection.');
end

%% ===== 2. Load LDR images + exposure times =====
% /!\ The LDR images must be selected in the same order as the exposure times listed in the .txt file
[LDRfiles,LDRpath] = uigetfile(ImageFormat,'MultiSelect','on','Select LDR images');
assert(~isequal(LDRfiles,0),'No LDR images selected.');
[TexpFile,Texppath] = uigetfile('.txt','Select txt file with exposure times');
assert(~isequal(TexpFile,0),'No exposure-time file selected.');
if ischar(LDRfiles), LDRfiles = {LDRfiles}; end
LDRImagesCounts = cell(size(LDRfiles));
Texp = readmatrix(fullfile(Texppath, TexpFile));

if strcmpi(ImageFormat,'*.CR2')                      % RAW images conversion
    for i=1:numel(LDRfiles)
        I = raw2rgb(fullfile(LDRpath, LDRfiles{1,i}), ...
            ColorSpace="camera", ...                 % Disable default color transfomation and stay in camera raw space
            WhiteBalanceMultipliers=[1 1 1 1], ...   % Disable default WB-correction (in-shot) 
            BitsPerSample=16, ...
            ApplyContrastStretch=false);             % No tone curve
        LDRImagesCounts{i} = double(I(:,:,2));       % Use only green channel
    end
else
    for i=1:numel(LDRfiles)
        LDRImagesCounts{i} = double(imread(fullfile(LDRpath, LDRfiles{1,i})));
        
        % /!\ (Optionnal) Linearity correction on raw images
        % coor = f(LDRImagesCounts{i});                      % compute the correction factor
        % LDRImagesCounts{i}=LDRImagesCounts{i}.*corr;       % apply the correction factor
        
    end
end

%% ===== 3. Dark correction =====
list = {'NONE','DARK SUBTRACTION'};
[Corr,tf] = listdlg('PromptString','Image correction?','ListString',list,'SelectionMode','single');
assert(tf==1,'No correction choice.');

if Corr==1
    LDRImagesCorr = LDRImagesCounts;
else
    [DARKfiles,DARKpath] = uigetfile(ImageFormat,'MultiSelect','on','Select Dark images');
    assert(~isequal(DARKfiles,0),'No dark images selected.');
    if ischar(DARKfiles), DARKfiles = {DARKfiles}; end
    DARKs = cell(size(DARKfiles));
    LDRImagesCorr = cell(size(LDRfiles));
    
    for i=1:numel(DARKfiles)
        if strcmpi(ImageFormat,'*.CR2')
            I = raw2rgb(fullfile(DARKpath, DARKfiles{1,i}), ...
                ColorSpace="camera", WhiteBalanceMultipliers=[1 1 1 1], ...
                BitsPerSample=16, ApplyContrastStretch=false);
            DARKs{i} = double(I(:,:,2));
        else
            DARKs{i} = double(imread(fullfile(DARKpath, DARKfiles{1,i})));
        end
        
        % /!\ Uncomment the chosen dark correction type
        % Type 1 : pixel per pixel correction. Requires not too noisy dark images
        % LDRImagesCorr{i} = max(LDRImagesCounts{i}-DARKs{i},1); 
        
        % Type 2 : subtract mean 
        % m = mean2(DARKs{i}(:)); LDRImagesCorr{i} = max(LDRImagesCounts{i} - m, 0);
        
        % Type 3: subtractmedian (robust)
        m = median(DARKs{i}(:)); LDRImagesCorr{i} = max(LDRImagesCounts{i} - m, 0);
        
        % /!\ (Optionnal) Linearity correction on dark corrected images
        % coor = f(LDRImagesCorr{i});                    % compute the correction factor
        % LDRImagesCorr{i}=LDRImagesCorr{i}.*corr;       % apply the correction factor
    end
end

%% ===== 4. Sort image series by increasing Texp =====
LDRSeries = table(Texp, LDRImagesCounts', LDRImagesCorr', ...
                  'VariableNames', {'Texp','ImagesCounts','ImagesCorr'});
LDRSeries = sortrows(LDRSeries, 'Texp');

%% ===== 5. HDR image generation =====
list = {'ALL ALGOS','BEST EXPOSURE','WEIGHTED AVERAGE TEXP','WEIGHTED AVERAGE TEXP LOG','LINEAR REGRESSION'};
[ALGO,tf] = listdlg('PromptString','Choose HDR algo','ListString',list,'SelectionMode','single');
assert(tf==1,'No algo selected.');

addpath("HDR_algo/");  % Folder containing the matlab functions

lmin = 0.2;
lmax = 5000;    % Logscale display, luminance max and min values

switch ALGO
    case 1
        HDR_images = cell(4,1);
        algoNames  = {'best','wavg','wavg_log','lin_reg'};
        HDR_images{1} = best_exposure(LDRSeries, sV, Dmin, Dmax);
        HDR_images{2} = weighted_average_texp(LDRSeries, sV, Dmin, Dmax, false);
        HDR_images{3} = weighted_average_texp(LDRSeries, sV, Dmin, Dmax, true);
        HDR_images{4} = linear_regression(LDRSeries, sV, Dmin, Dmax);
        figure;
        for k=1:4
            subplot(2,3,k); imagesc((HDR_images{k})); set(gca, 'ColorScale', 'log'); title(sprintf('Algo %d',k));         
            % caxis([lmin, lmax]);
        end
    case 2
        HDR_images = best_exposure(LDRSeries, sV, Dmin, Dmax);
        algoNames  = {'best'};
        figure; imagesc((HDR_images)); axis square; colorbar; set(gca, 'ColorScale', 'log'); title('Best exposure'); 
        % caxis([lmin, lmax]);
    case 3
        HDR_images = weighted_average_texp(LDRSeries, sV, Dmin, Dmax, false);
        algoNames  = {'wavg'};
        figure; imagesc((HDR_images)); axis square; colorbar; set(gca, 'ColorScale', 'log'); title('Average weighted by Texp'); 
        % caxis([lmin, lmax]);
    case 4
        HDR_images = weighted_average_texp(LDRSeries, sV, Dmin, Dmax, true);
        algoNames  = {'wavg_log'};
        figure; imagesc((HDR_images)); axis square; colorbar; set(gca, 'ColorScale', 'log'); title('Average in log weighted by Texp'); 
        % caxis([lmin, lmax]);        
    case 5
        HDR_images = linear_regression(LDRSeries, sV, Dmin, Dmax);
        algoNames  = {'lin_reg'};
        figure; imagesc((HDR_images)); axis square; colorbar; set(gca, 'ColorScale', 'log'); title('Linear regression'); 
        % caxis([lmin, lmax]); 
end


%% ===== 6. Save (.mat + Radiance .hdr) =====
list = {'YES','NO'};
[SAVE,tf] = listdlg('PromptString','Save HDR images?','ListString',list,'SelectionMode','single');
if tf==1 && SAVE==1
    Name = inputdlg({'Enter base file name (no extension):'},'Input',[1 60],{''});
    if ~isempty(Name) && ~isempty(Name{1})
        base = Name{1};
        % Save .mat
        save(base, 'HDR_images');

        % Save .hdr (Radiance RGBE) which is widely used in daylight glare studies
        if iscell(HDR_images)
            for k = 1:numel(HDR_images)
                outname = sprintf('%s_%s.hdr', base, algoNames{k});
                write_hdr_safely(outname, HDR_images{k});
            end
        else
            outname = sprintf('%s.hdr', base);
            write_hdr_safely(outname, HDR_images);
        end
        fprintf('Saved MAT: %s.mat and HDR(s) with base "%s"\n', base, base);
    end
end


%% ===== Functions used in the main =====

function write_hdr_safely(filename, img)
% - Ensures finite, nonnegative
% - For grayscale, replicates to RGB
% - Leaves magnitudes as-is (Radiance RGBE is lossy ~0.4%)

img = double(img);
img(~isfinite(img)) = 0;
img = max(img, 0);

if ndims(img)==2
    rgb = repmat(img, [1 1 3]);
elseif ndims(img)==3 && size(img,3)==3
    rgb = img;
end

hdrwrite(rgb, filename);
end
