## Overview

Iterative Subtraction Independent Component Analysis (IS-ICA) is a method for thoroughly mapping brain networks from fMRI data. The IS-ICA procedure involves four main steps: identification of highly repeatable components, component estimation using random partition concatenated ICA (RPC-ICA), removal of the estimated components, and tensor clustering to identify consistently recovered components as the final output of the algorithm. This repository contains the MATLAB scripts used to implement the IS-ICA procedure. 



## Requirements

- NIfTI toolbox

  

## Main Scripts and Workflow

The IS-ICA analysis consists of eight main MATLAB scripts, which are executed in the following order:

| Script                              | Description                                                  |
| ----------------------------------- | ------------------------------------------------------------ |
| `m1_regress_out_parcel.m`           | Regresses out highly repeatable components identified in previous rounds to obtain residual fMRI data for the next round. |
| `m2_nii2mat.m`                      | Converts 4D NIfTI fMRI data into MAT files.                  |
| `m3_Seed_creation.m`                | Runs ICA multiple times and identifies highly repeatable components as seeds for subsequent RPC-ICA decomposition. |
| `m4_ISICA_information_collection.m` | Performs RPC-ICA decomposition using the ICA seeds from the current round as references. |
| `m5_show_ISICA_comps.m`             | Visualizes the estimated IS-ICA components.                  |
| `m6_cluster_results.m`              | Performs tensor clustering of the RPC-ICA results and determines the number of clusters. |
| `m7_compare_cluster_results.m`      | Visualizes representative component maps and mean overlap consistency for each clusters. |
| `m8_select_centroid_show.m`         | Selects centroid components from eligible clusters and collects their spatial maps as the final IS-ICA components for the current round. |

IS-ICA uses an iterative procedure to progressively estimate additional functional components. In Round 1, `m1_regress_out_parcel.m` is skipped, and `m2_nii2mat.m` is applied directly to the original fMRI data. In subsequent rounds, `m1_regress_out_parcel.m` removes highly repeatable components identified in the previous rounds from the original data, and the resulting residual data are processed by `m2_nii2mat.m`. The remaining scripts (`m3`–`m8`) are repeated in each round. If no highly repeatable components are identified in `m3_Seed_creation.m`, the IS-ICA algorithm terminates.



## Citation

If you use this code in your research, please cite the associated publication:

[Add reference here]