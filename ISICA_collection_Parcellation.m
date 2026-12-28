function S_ref = ISICA_collection_Parcellation(dataDIR,S_seed,Comp,method,ICA_MO)
% PURPOSE
% Information collection of IS-ICA
%
% INPUTS 
% dataDIR:    (string) folder containing one <subject>.mat per subject
% S_seed:     (matrix/vector) estimated seed(s) by seed creation of ICA
% Comp:       (scalar) number of extracted components for information collection
% method:     (string) 'FastICA'/'InfomaxICA'
% ICA_MO:     (scalar) ICA model order
%
% OUTPUTS
% S_ref:     (matrix/vector) final estimated component by IS-ICA


file = dir([dataDIR filesep '*.mat']);
cont = 0;
S_ref = S_seed;
for isSub = 1:length(file)
    load([dataDIR filesep file(isSub).name]);
    for Ind = 1:size(data,1)/Comp
        cont = cont+1;
        data_ICA = [S_ref data((Ind-1)*Comp+1:Ind*Comp,:)'];
        [S,W,iq,step]= RunICA(data_ICA,1,Comp+size(S_ref,2),method);
        rho = corr(S',S_ref);
        [sort_rho,maxInd] = max(abs(rho));
        rho_seed = mean(max(abs(corr(S(maxInd,:)',S_seed))'));
        fprintf('%s\n',['ISICA using ICA MO ' num2str(ICA_MO) ': Round ' num2str(cont)...
            '  It rho:' num2str(mean(sort_rho))...
            '  Seed rho:' num2str(rho_seed)]);
        if mean(sort_rho)>0.5
            S_ref = S(unique_unsorted(maxInd),:)';
        else
            break;
        end
    end
end
