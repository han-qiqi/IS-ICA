% m4_ISICA_information_collection  Decomposition using the randomly partitioned and concatenated ICA (RPC-ICA)
%
% PURPOSE 
%   Decomposes the fMRI data of the current round with RPC-ICA, 
%   using ICA Seeds obtained by m3_Seed_creation.m as reference
%
% INPUTS
%   fMRI data (original data in Round 1 and residual data in subsequent rounds).
%   ICA seeds from m3_Seed_creation.
%
% OUTPUTS
%   RPC-ICA component collections for the current round.

clc
clear
close all

tic
%% User setting
Comp = 100;              % number of extracted components for information collection
NumSeed = 50;            % number of seed components in each partition block of S_seeds
ICA_MOs = 100:100:1000;  % ICA model orders: 100, 200, ..., 1000 (10 values)
Round = 5;               % index of the current round of the IS-ICA pipeline

nifti_path = '';         % Path to the NIfTI toolbox.
path(path,nifti_path);
load fsl_mask.mat;       % User-provided brain mask (NOT included in this repo); variable `Mask` inside
scriptDIR = fileparts(mfilename('fullpath'));
dataDIR = fullfile(scriptDIR, 'Regressed_data_mat');
RoundDIR = fullfile(scriptDIR, ['Round#' num2str(Round)]);
OutputDIR = fullfile(RoundDIR, 'RPC_ICA_Results');
if ~exist(OutputDIR,'dir')
    mkdir(OutputDIR);
end

%%
for i = 1:numel(ICA_MOs)
    ICA_MO = ICA_MOs(i);
    %% Information collection
    load(fullfile(RoundDIR, 'Seed_Results', ['CICAwithCBTC_d' num2str(ICA_MO) '.mat']));
    AllIS = ceil(size(S_seeds,1)/NumSeed);
    S_collection = [];
    for is = 1:AllIS
        isSeed = (is-1)*NumSeed+1;
        if isSeed+NumSeed-1>size(S_seeds,1)
            S_seed = S_seeds(isSeed:end,:)';
        else
            S_seed = S_seeds(isSeed:isSeed+NumSeed-1,:)';
        end
        S_ref = ISICA_collection_Parcellation(dataDIR,S_seed,Comp,'FastICA',ICA_MO);
        S_collection = [S_collection S_ref];
    end
    outputFile = fullfile(OutputDIR, ['Collection_#' num2str(ICA_MO) '.mat']);
    save(outputFile,'S_collection','-v7.3');
end

%%
toc
