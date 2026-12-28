% m5_show_ISICA_comps  Visualization of IS-ICA components.
%
% INPUTS
%   IS-ICA component collections from m4_ISICA_information_collection.
% 
% OUTPUTS
%   PNG images of the IS-ICA components.

clc
clear
close all

tic
%% User setting
Round = 5;               % index of the current round of the IS-ICA pipeline
load fsl_mask.mat;       % User-provided brain mask (NOT included in this repo); variable `Mask` inside

%%
scriptDIR = fileparts(mfilename('fullpath'));
%path(path,[scriptDIR filesep 'Show_3D_GlassBrain']);
InputDIR = fullfile(scriptDIR, ['Round#' num2str(Round)], 'RPC_ICA_Results');

Thr = 2.3;  % z-score threshold for display
for MO = 100:100:1000
    OutPutDIR = fullfile(InputDIR, 'ISICA_Png', ['MO#' num2str(MO)]);
    if ~exist(OutPutDIR,'dir')
        mkdir(OutPutDIR);
    end
    load([InputDIR filesep 'Collection_#' num2str(MO) '.mat']);
    %% Threshold spatial
    for is = 1:size(S_collection,2)
        spatial_maps = S_collection(:,is);
        spatial_maps = zscore(spatial_maps);
        spatial_maps(abs(spatial_maps)<Thr)=0;
        OutVolume = zeros(size(Mask));
        OutVolume(Mask>0) = spatial_maps;
        %% Sign matching
        [~,PeakInd] = max(abs(OutVolume(:)));
        if OutVolume(PeakInd)<0
            OutVolume = -OutVolume;
        end
        %% Show 3D glass brain
        figure;
        f_show_3D_brain(OutVolume,0.2);
        saveas(gca,[OutPutDIR filesep '#' num2str(is,'%03d') '.png'],'png');
        close all
    end
end

%%
toc