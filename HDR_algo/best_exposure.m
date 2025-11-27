function [image_HDR]=best_exposure(LDRSeries, sV, Dmin, Dmax)
%  DESCRIPTION:
%  This script merges a set of Low Dynamic Range (LDR) images captured at 
%  different exposure times into a single High Dynamic Range (HDR) image
%  using the best exposure merging principle.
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
%
%  OUTPUTS :
% - image_HDR, the resulting HDR luminance image
%
%  LICENSE:
%  This code is licensed under the MIT License.
%  Copyright (c) 2025 EPM 21NRM01 HiDyn
%  See the LICENSE file in the project root for full license text.
% ----------------------------------------------------------

Texp = LDRSeries.Texp;
ImagesCounts = LDRSeries.ImagesCounts;
ImageCorr = LDRSeries.ImagesCorr;
N=size(Texp,1);

weight_count=zeros(size(ImagesCounts{1}));

weight = cell(N, 1);
for i=1:N
   weight{i}=zeros(size(ImagesCounts{1}));
   weight{i}(ImagesCounts{N-i+1} >Dmin & ImagesCounts{N-i+1} <Dmax & weight_count==0 )=1;
   weight_count(ImagesCounts{N-i+1} >Dmin & ImagesCounts{N-i+1} <Dmax & weight_count==0)=1;
end

numerator=zeros(size(ImageCorr{1}));

for i=1:N
   numerator=numerator+((1./sV)*weight{i}.*ImageCorr{N-i+1}/Texp(N-i+1));
end

image_HDR=numerator;
image_HDR(image_HDR==0) = nan;
end