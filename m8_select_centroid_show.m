% m8_select_centroid_show  Select the representative component of each cluster
%
% PURPOSE
%    Selects the centroid component from each cluster containing members
%    from at least NumElement model orders. Collects the selected spatial
%    maps into `ISICA` as the final output of the current round.
%
% INPUTS 
%   Cluster results from m6_cluster_results
%   IS-ICA component collections from m4_ISICA_information_collection.
%   Component PNGs from m5_show_ISICA_comps.
%
% OUTPUTS
%   ISICA_Num_<NumElement>.mat containing `ISICA` (voxels x components)
%   Corresponding centroid component PNGs.                                       

clc
clear
close all

tic
%% User setting
scriptDIR = fileparts(mfilename('fullpath'));
% Parameter
Round = 5;
NumCluster = 296;  % cluster number selected in m6_cluster_results
NumElement = 8;
%%
RoundDIR = fullfile(scriptDIR, ['Round#' num2str(Round)]);
load([RoundDIR filesep 'ClusterResults_intersection_min_al.mat']);
Ind1 = [];Ind2 = [];
for is = 1:10
    Ind1 = [Ind1 is*ones(1,length(Index{is}))];
    Ind2 = [Ind2 Index{is}];
end
Index = [Ind1;Ind2];
%%
OutputDIR = [RoundDIR filesep 'ultimate_Png_Num_' num2str(NumElement)];
if ~exist(OutputDIR,'dir')
    mkdir(OutputDIR);
end
cont = 0;
for isCluster = 1:NumCluster
    isCluster
    P = find(partition(NumCluster,:)==isCluster);
    for isP = 1:length(P)
        MO(isP) = Index(1,P(isP));
    end
    if length(unique(MO))>=NumElement
        cont = cont+1;
        [~,ind]=min(sum(dist(P,P)));
        CentroidIndex = P(ind);
        MO = Index(1,CentroidIndex);
        isComp = Index(2,CentroidIndex);
        load(fullfile(RoundDIR,'RPC_ICA_Results', ['Collection_#' num2str(MO*100) '.mat']));
        ISICA(:,cont) = S_collection(:,isComp);
        SOURCE = [RoundDIR filesep 'RPC_ICA_Results' filesep 'ISICA_Png' filesep 'MO#' num2str(MO*100) filesep '#' num2str(isComp,'%03d') '.png'];
        DESTINATION = [OutputDIR filesep '#' num2str(cont) '_isCluster#' num2str(isCluster) '.png'];
        copyfile(SOURCE,DESTINATION);
    end
    clear MO  
end
save([RoundDIR filesep 'ISICA_Num_' num2str(NumElement) '.mat'],'ISICA','-v7.3');
%%
toc