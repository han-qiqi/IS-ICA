% m6_cluster_results  Application of tensor clustering
% 
% PURPOSE
%   Clusters RPC-ICA components from different model orders within the
%   current round.
%
% INPUTS
%   RPC-ICA results from m4_ISICA_information_collection. 
% 
% OUTPUTS
%   cluster results of the current round and the selected number of clusters.                     

clc
clear
close all

tic
%% User setting
Round = 5;  % index of the current round of the IS-ICA pipeline
scriptDIR = fileparts(mfilename('fullpath'));
RoundDIR = fullfile(scriptDIR, ['Round#' num2str(Round)]);
InputDIR = fullfile(RoundDIR, 'RPC_ICA_Results');

%% Cluster
S = [];
cont = 0;
for isMO = 100:100:1000
    isMO
    cont = cont+1;
    load([InputDIR '/Collection_#' num2str(isMO) '.mat']);
    S = [S abs(zscore(S_collection))>2.3];
    Index{cont} = 1:size(S_collection,2);
end
for is = 1:size(S,2)
    for js = 1:size(S,2)
        Similarity(is,js) = sum(S(:,is)&S(:,js))/min([sum(S(:,is)) sum(S(:,js))]);
    end
end

dist = 1-Similarity;
dist = gpuArray(dist);
[partition,Z,order]=hcluster(dist,'al');
ri=rindex(dist,partition);
ri(1) = nan;
figure;
plot(ri);
save([RoundDIR '/ClusterResults_intersection_min_al'],'ri','partition','dist','Index');

%% Cluster number selection
NumElement = 8;
Hu = HuIndex(dist,partition,NumElement); 
NumCluster = find(Hu==max(Hu))
figure;plot(Hu)

%%
toc