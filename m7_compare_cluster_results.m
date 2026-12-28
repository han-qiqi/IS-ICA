% m7_compare_cluster_results  Visualization of cluster results.
%
% PURPOSE
%   For each cluster with members from >= NumElement model orders, tiles
%   one example component map per model order into a single PNG, annotated
%   with the cluster's mean overlap consistency.
%
% INPUTS
%   Cluster results and selected number of clusters from m6_cluster_results.
%
% OUTPUTS
%   PNG images showing representative component maps and overlap
%   consistency for the selected cluster.

clc
clear
close all

tic
%%
Round = 5;
scriptDIR = fileparts(mfilename('fullpath'));
RoundDIR = fullfile(scriptDIR, ['Round#' num2str(Round)]);
load([RoundDIR filesep 'ClusterResults_intersection_min_al.mat']);
Ind1 = [];Ind2 = [];
for is = 1:10
    Ind1 = [Ind1 is*ones(1,length(Index{is}))];
    Ind2 = [Ind2 Index{is}];
end
Index = [Ind1;Ind2];
%%
NumCluster = 296;  % cluster number selected in m6_cluster_results
s=clusterstat(dist,partition(NumCluster,:),0);
OutPutDIR = [RoundDIR filesep 'NumCluster' num2str(NumCluster)];
if ~exist(OutPutDIR,'dir')
    mkdir(OutPutDIR);
end
cont = 0;
for isCluster = 1:NumCluster
    ComponentIndex = find(partition(NumCluster,:)==isCluster);
    for isP = 1:length(ComponentIndex)
        MO(isP) = Index(1,ComponentIndex(isP)); 
    end
    S = dist(ComponentIndex,ComponentIndex); 
    S(eye(size(S))==1) = []; 
    Consistency = 1-mean(S); 
    close all;
    if length(unique(MO))>=8
        cont = cont+1;
        for is = 1:length(ComponentIndex)
            MO = Index(1,ComponentIndex(is));
            isComp = Index(2,ComponentIndex(is));
            Im= imread([RoundDIR filesep 'RPC_ICA_Results' filesep 'ISICA_Png' filesep 'MO#' num2str(MO*100) filesep '#' num2str(isComp,'%03d') '.png']);
            Ind1 = max(Im(:,:,1)~=255);
            Ind2 = max(Im(:,:,1)'~=255);
            Im = Im(Ind2,Ind1,:);
            subplot(2,5,MO); 
            imshow(Im);title(['MO#' num2str(MO*100)],'fontsize',14);
        end
        saveas(gca,[OutPutDIR filesep '#' num2str(cont) '_Cluster#' num2str(isCluster) '_Consistency_' num2str(Consistency) '.png'],'png');
    end
    clear MO
end
%%
toc