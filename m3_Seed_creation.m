% m3_Seed_creation  Seed creation of ISICA
%
% PURPOSE
%   Runs ICA multiple times and identifies highly repeatable components
%   as seeds for the subsequent decomposition.
%
% INPUTS
%   fMRI data (original data in Round 1 and residual data in subsequent rounds).                                           
%
% OUTPUTS
%   Estimated ICA seeds for the current round.

clc
clear
close all

tic
%% User setting
nifti_path = 'E:\code_matlab\MATLAB\My_function\toolbox\NIFTI'; % Path to the NIfTI toolbox.
path(path,nifti_path);
load fsl_mask.mat;       % User-provided brain mask (NOT included in this repo); variable `Mask` inside
% Parameters
Round = 5;               % index of the current round of the IS-ICA pipeline
Comps   = 100:100:1000;  % ICA model orders: 100, 200, ..., 1000 (10 values)
numRuns = 10;            % number of repeated ICA runs

%% 
scriptDIR = fileparts(mfilename('fullpath'));
dataDIR = fullfile(scriptDIR, 'Regressed_data_mat');
OutputDIR = fullfile(scriptDIR, ['Round#' num2str(Round)], 'Seed_Results');
if ~exist(OutputDIR,'dir')
    mkdir(OutputDIR);
end
files = dir(fullfile(dataDIR, '*.mat'));
NumSub = length(files);

%%
for i = 1:numel(Comps)
    Comp = Comps(i);
    %% Load and preprocess data
    data_ICA = [];
    for isSub = 1:NumSub
        fprintf('Loading subject %d/%d: %s\n', isSub, NumSub, files(isSub).name);
        load(fullfile(dataDIR, files(isSub).name));
        data_ICA = [data_ICA data'];         
        [coeff, score, latent] = pca(data_ICA);
        data_ICA = score(:, 1:Comp);
    end
    %% ICA decomposition with ICASSO
    [S, W, iq, step] = RunICA(data_ICA, numRuns, Comp, 'FastICA');
    
    %% Stability selection
    [~,iq_ind] = sort(iq,'descend');
    numSeed = sum(iq>0.9);
    S_seeds = S(iq_ind(1:numSeed),:);
    
    %%
    if max(iq)<=0.9
        fprintf('No highly repeatible components is identified in Round# %d', Round);
    else
        outputFile = fullfile(OutputDIR, ['CICAwithCBTC_d' num2str(Comp) '.mat']);
        save(outputFile, 'S_seeds', '-v7.3');
    end
end

toc;