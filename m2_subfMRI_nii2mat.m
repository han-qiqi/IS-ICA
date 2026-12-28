% m2_subfMRI_nii2mat  Convert NIfTI files to Mat files.
%
% INPUTS
%   4D NIfTI fMRI data.
%
% OUTPUTS
%   MAT files containing `data` (timepoints x voxels).
%
% NOTE 
%   Regressed_data/ holds the residual data produced by
%   m1_regress_out_parcel.m from round 2 on; 
%   in round 1, place the original fMRI data there instead.

clc
clear
close all

tic
%% User setting
nifti_path = '';        % Path to the NIfTI toolbox.
path(path,nifti_path);
load fsl_mask.mat;      % User-provided brain mask (NOT included in this repo); variable `Mask` inside
DELETE_INPUT = true;    % Set false to keep inputs when processing original data

%%
scriptDIR = fileparts(mfilename('fullpath'));
dataDIR = fullfile(scriptDIR, 'Regressed_data');
OutputDIR = fullfile(scriptDIR, 'Regressed_data_mat');
if ~exist(OutputDIR,'dir')
    mkdir(OutputDIR);
end
file = dir([dataDIR filesep '*.nii.gz']);

for isSub = 1:length(file)
    if exist([dataDIR filesep file(isSub).name],'file')
        img = load_nii([dataDIR filesep file(isSub).name]);
        data4D = permute(img.img,[4 1 2 3]);
        data = double(data4D(:,Mask==1));
        data = data-repmat(mean(data),size(data,1),1);
        save([OutputDIR filesep file(isSub).name(1:end-7) '.mat'],'data','-v7.3');
        if DELETE_INPUT
            delete([dataDIR filesep file(isSub).name]);
        end
    end
end

%%
toc