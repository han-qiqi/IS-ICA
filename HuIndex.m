function Hu = HuIndex(dist,partition,NumElement)
% PURPOSE
% Count clusters with at least NumElement members for each candidate k.
%
% INPUTS 
% dist:        (matrix)  distance matrix between components
% partition:   (matrix)  cluster assignments, one hierarchy cut per row
% NumElement:  (scalar)  minimum cluster size counted as populated
%
% OUTPUTS
% Hu:          (vector)  populated-cluster count at each cut

N=size(partition,1);

% Number of clusters in each partition
Ncluster=max(partition');

disp('Computing Hu-index...');

for k=1:N
    k
    s=clusterstat(dist,partition(k,:),0);
    Hu(k,1) = sum(s.N>=NumElement);
end
end