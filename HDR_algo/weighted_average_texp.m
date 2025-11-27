function [image_HDR]=weighted_average_texp(LDRSeries, sV, Dmin, Dmax, log)
%  DESCRIPTION:
%  This script merges a set of Low Dynamic Range (LDR) images captured at 
%  different exposure times into a single High Dynamic Range (HDR) image
%  using the exposure time-weighted average merging principle.
%
%  PROJECT: 21NRM01 HiDyn
%  Funded by the European Partnership on Metrology, co-financed from the 
%  European Union’s Horizon Europe Research and Innovation Programme and by 
%  the Participating States.
%  https://www.hidyn.ptb.de
%
%  Adapted by A. Dupiau & L. Gevaux from code of A. Ferrero and A. Saez
%  June 14th, 2024
%  Edited 2025/01/28
%  Edited 2025/10/06
%
%  INPUTS :
% - LDRSeries is a table containing exposure times ('Texp'), raw LDR images
%   in counts ('ImagesCounts') & LDR images corrected from the dark 
%   ('ImagesCorr').
% - sV the luminous responsivity, i.e. the luminance to count/ms conversion 
%   factor.
% - Dmin and Dmax, minimum and maximum threshold defining well-exposed
%   pixels in count.
% - log: (optional) boolean, true to use log domain. DEFAULT: log = false.

%  OUTPUTS :
% - image_HDR, the resulting HDR luminance image
%
%  LICENSE:
%  This code is licensed under the MIT License.
%  Copyright (c) 2025 EPM 21NRM01 HiDyn
%  See the LICENSE file in the project root for full license text.
% ----------------------------------------------------------

if nargin < 5
    log = false; % default setting
end
    
Texp = LDRSeries.Texp;
ImagesCounts = LDRSeries.ImagesCounts;
ImageCorr = LDRSeries.ImagesCorr;
N=size(Texp,1);

% Convert cells to 3D matrices for the LDR images and the DARKs images
AllImagesCounts = zeros(size(ImagesCounts{1}, 1), size(ImagesCounts{1}, 2), N);
AllImagesCorr = zeros(size(ImagesCounts{1}, 1), size(ImagesCounts{1}, 2), N);
Q = ones(size(ImagesCounts{1}, 1), size(ImagesCounts{1}, 2), N);

for i=1:N
    AllImagesCounts(:,:,i) = ImagesCounts{i};
    AllImagesCorr(:,:,i) = ImageCorr{i};
end

% Create a 3D matrix containing the series of t_exp
T = zeros(size(ImagesCounts{1}, 1), size(ImagesCounts{1}, 2), N);
for i=1:N
    T(:,:,i) = Texp(i);
end

% Apply threshold on the images before dark correction
Q(AllImagesCounts<Dmin)=nan;
Q(AllImagesCounts>Dmax)=nan;

% HRD merging
if log==false
    image_HDR = (1./sV)*(sum(Q.*AllImagesCorr,3,"omitnan")./sum(Q.*T,3,"omitnan"));
else
    Q(AllImagesCorr==0)=nan;
    log_image_HDR = ( sum(Q.*T.*log10(abs((1./sV).*AllImagesCorr./T)),3,"omitnan")./sum(Q.*T,3,"omitnan") );
    image_HDR=10.^(log_image_HDR);

end